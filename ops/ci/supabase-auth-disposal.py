#!/usr/bin/env python3
"""Guard and execute disposal of exactly one reviewed Supabase Auth account.

This is intentionally separate from migration apply. It never prints the user ID,
email, tokens, backup contents, or other account fields. The caller must upload a
recovery backup successfully between the prepare and delete steps.
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import os
from pathlib import Path
import re
import stat
import subprocess
import sys


UUID = re.compile(r"[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}\Z")
FIXED_CATALOG = "public.monetization_catalog"
FIXED_CATALOG_ROWS = 22


def read_csv(path: Path) -> list[dict[str, str]]:
    with path.open(newline="") as handle:
        return list(csv.DictReader(handle))


def run_query(sql: str, stem: str, ref: str, *, read_only: bool = True, file: Path | None = None) -> None:
    command = ["supabase", "db", "query"]
    if file is not None:
        command += ["--file", str(file)]
    else:
        command.append(sql)
    if read_only:
        command.append("--read-only")
    else:
        command.append("--yes")
    command += [f"--remote={ref}", "--agent=no", "--output", "csv"]
    with open(f"{stem}.csv", "wb") as output, open(f"{stem}-error.log", "wb") as error:
        result = subprocess.run(command, stdout=output, stderr=error, check=False)
    if result.returncode:
        raise RuntimeError(f"Hosted query {stem} failed with exit code {result.returncode}; details were not printed")


def project_ref() -> str:
    ref = os.environ.get("SUPABASE_ID", "").strip()
    if not re.fullmatch(r"[a-z]{20}", ref):
        raise RuntimeError("A valid SUPABASE_ID is required; its value is hidden")
    if not os.environ.get("SUPABASE_ACCESS_TOKEN", "").strip():
        raise RuntimeError("SUPABASE_ACCESS_TOKEN is required; its value is hidden")
    return ref


def validate_inventory(prefix: str, *, expected_auth_users: int) -> None:
    baseline = [
        line.strip()
        for line in Path("ops/ci/reviewed-remote-baseline.txt").read_text().splitlines()
        if line.strip()
    ]
    history = [row["version"] for row in read_csv(Path(f"{prefix}-history.csv"))]
    local_versions = sorted(
        match.group(1)
        for path in Path("supabase/migrations").glob("*.sql")
        if (match := re.fullmatch(r"([0-9]+)_.*\.sql", path.name))
    )
    if history != sorted(baseline) and history != local_versions:
        raise RuntimeError("Hosted migration history matches neither the reviewed baseline nor the complete reviewed set")

    counts = {row["relation"]: int(row["row_count"]) for row in read_csv(Path(f"{prefix}-counts.csv"))}
    if counts.get("auth.users") != expected_auth_users:
        raise RuntimeError(f"Expected exactly {expected_auth_users} Auth user(s); inventory changed")
    for relation, count in counts.items():
        if relation == "auth.users":
            continue
        expected = FIXED_CATALOG_ROWS if relation == FIXED_CATALOG else 0
        if count != expected:
            raise RuntimeError(f"Unexpected data in {relation}; disposal is forbidden")
    if FIXED_CATALOG not in counts or "public.profiles" not in counts:
        raise RuntimeError("Required public inventory relations are missing")

    storage_rows = read_csv(Path(f"{prefix}-storage-counts.csv"))
    if len(storage_rows) != 1:
        raise RuntimeError("Storage inventory is incomplete")
    if int(storage_rows[0]["bucket_count"]) != 0 or int(storage_rows[0]["object_count"]) != 0:
        raise RuntimeError("Storage configuration/objects changed; disposal is forbidden")


def target_from_host(ref: str, stem: str) -> str:
    run_query("SELECT id::text AS user_id FROM auth.users ORDER BY id", stem, ref)
    rows = read_csv(Path(f"{stem}.csv"))
    if len(rows) != 1:
        raise RuntimeError("The hosted target is not exactly one Auth account")
    user_id = rows[0].get("user_id", "")
    if not UUID.fullmatch(user_id):
        raise RuntimeError("The hosted Auth account ID is not a valid UUID")
    return user_id.lower()


def write_private(path: Path, content: str) -> None:
    path.write_text(content)
    path.chmod(stat.S_IRUSR | stat.S_IWUSR)


def prepare(args: argparse.Namespace) -> None:
    ref = project_ref()
    validate_inventory(args.prefix, expected_auth_users=1)
    user_id = target_from_host(ref, f"{args.prefix}-target")
    target = {
        "user_id": user_id,
        "inventory_sha256": hashlib.sha256(Path(f"{args.prefix}-counts.csv").read_bytes()).hexdigest(),
        "history_sha256": hashlib.sha256(Path(f"{args.prefix}-history.csv").read_bytes()).hexdigest(),
    }
    write_private(Path("disposal-target.json"), json.dumps(target, indent=2) + "\n")
    print("::notice::Prepared exactly one reviewed Auth account for disposal; its identifier is hidden.")


def deletion_sql(user_id: str) -> str:
    if not UUID.fullmatch(user_id):
        raise RuntimeError("Refusing to generate deletion SQL for an invalid UUID")
    return f"""BEGIN ISOLATION LEVEL SERIALIZABLE;
DO $disposal$
DECLARE
  v_target constant uuid := '{user_id}';
  v_table regclass;
  v_count bigint;
  v_expected bigint;
BEGIN
  LOCK TABLE auth.users IN ACCESS EXCLUSIVE MODE;
  LOCK TABLE storage.buckets IN ACCESS EXCLUSIVE MODE;
  LOCK TABLE storage.objects IN ACCESS EXCLUSIVE MODE;

  IF (SELECT count(*) FROM auth.users) <> 1 THEN
    RAISE EXCEPTION 'Disposal guard: expected one Auth user';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM auth.users WHERE id = v_target) THEN
    RAISE EXCEPTION 'Disposal guard: reviewed Auth user changed';
  END IF;
  IF (SELECT count(*) FROM storage.buckets) <> 0
     OR (SELECT count(*) FROM storage.objects) <> 0 THEN
    RAISE EXCEPTION 'Disposal guard: Storage state changed';
  END IF;

  FOR v_table IN
    SELECT c.oid::regclass
    FROM pg_catalog.pg_class c
    JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public' AND c.relkind IN ('r', 'p')
    ORDER BY c.oid::regclass::text
  LOOP
    EXECUTE format('LOCK TABLE %s IN ACCESS EXCLUSIVE MODE', v_table);
    EXECUTE format('SELECT count(*) FROM %s', v_table) INTO v_count;
    IF v_table = 'public.monetization_catalog'::regclass THEN
      v_expected := 22;
    ELSE
      v_expected := 0;
    END IF;
    IF v_count <> v_expected THEN
      RAISE EXCEPTION 'Disposal guard: public data changed in %', v_table;
    END IF;
  END LOOP;

  DELETE FROM auth.users WHERE id = v_target;
  GET DIAGNOSTICS v_count = ROW_COUNT;
  IF v_count <> 1 THEN
    RAISE EXCEPTION 'Disposal guard: expected to delete one Auth user';
  END IF;

  IF (SELECT count(*) FROM auth.users) <> 0
     OR (SELECT count(*) FROM auth.identities) <> 0
     OR (SELECT count(*) FROM auth.sessions) <> 0
     OR (SELECT count(*) FROM auth.refresh_tokens) <> 0 THEN
    RAISE EXCEPTION 'Disposal guard: Auth cleanup incomplete; rolling back';
  END IF;
END
$disposal$;
COMMIT;
"""


def verify_auth_empty(ref: str, stem: str) -> None:
    run_query(
        "SELECT (SELECT count(*) FROM auth.users) AS users, "
        "(SELECT count(*) FROM auth.identities) AS identities, "
        "(SELECT count(*) FROM auth.sessions) AS sessions, "
        "(SELECT count(*) FROM auth.refresh_tokens) AS refresh_tokens",
        stem,
        ref,
    )
    rows = read_csv(Path(f"{stem}.csv"))
    if len(rows) != 1 or any(int(value) != 0 for value in rows[0].values()):
        raise RuntimeError("Auth users/identities/sessions/refresh tokens are not all empty")


def delete(args: argparse.Namespace) -> None:
    ref = project_ref()
    validate_inventory(args.prefix, expected_auth_users=1)
    target_path = Path("disposal-target.json")
    target = json.loads(target_path.read_text())
    user_id = target.get("user_id", "")
    if not isinstance(user_id, str) or not UUID.fullmatch(user_id):
        raise RuntimeError("The reviewed target file is invalid")
    if target_from_host(ref, f"{args.prefix}-target") != user_id.lower():
        raise RuntimeError("The hosted Auth account changed after backup; deletion is forbidden")

    sql_path = Path("disposal-delete.sql")
    write_private(sql_path, deletion_sql(user_id.lower()))
    run_query("", f"{args.prefix}-delete", ref, read_only=False, file=sql_path)
    verify_auth_empty(ref, f"{args.prefix}-postdelete")
    sql_path.unlink(missing_ok=True)
    print("::notice::Disposed exactly one Auth account; users, identities, sessions, and refresh tokens are empty.")


def verify(args: argparse.Namespace) -> None:
    ref = project_ref()
    validate_inventory(args.prefix, expected_auth_users=0)
    verify_auth_empty(ref, f"{args.prefix}-auth-verify")
    print("::notice::Verified zero Auth accounts and no application/Storage data; reviewed history is unchanged.")


def main() -> None:
    parser = argparse.ArgumentParser()
    subparsers = parser.add_subparsers(dest="command", required=True)
    for name, handler in (("prepare", prepare), ("delete", delete), ("verify", verify)):
        subparser = subparsers.add_parser(name)
        subparser.add_argument("--prefix", required=True)
        subparser.set_defaults(handler=handler)
    args = parser.parse_args()
    try:
        args.handler(args)
    except (OSError, RuntimeError, ValueError, KeyError, json.JSONDecodeError) as error:
        print(f"::error::Auth disposal stopped: {error}")
        raise SystemExit(1)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Read-only hosted Supabase schema/history/exact-count inventory for CI.

Only metadata and COUNT(*) results are written. Application rows, Auth identities,
Storage object names, and credential values are never selected or printed.
"""

from __future__ import annotations

import argparse
import csv
import os
from pathlib import Path
import re
import subprocess
import sys


IDENTIFIER = re.compile(r"[A-Za-z_][A-Za-z0-9_]*\Z")
FIXED_CONFIG_COUNTS = {"public.monetization_catalog": 22}


def read_csv(path: Path) -> list[dict[str, str]]:
    with path.open(newline="") as handle:
        return list(csv.DictReader(handle))


def run_query(sql: str, stem: str, ref: str) -> None:
    command = [
        "supabase",
        "db",
        "query",
        sql,
        "--read-only",
        f"--remote={ref}",
        "--agent=no",
        "--output",
        "csv",
    ]
    with open(f"{stem}.csv", "wb") as output, open(f"{stem}-error.log", "wb") as error:
        result = subprocess.run(command, stdout=output, stderr=error, check=False)
    if result.returncode:
        print(f"::error::Read-only hosted query failed; see sanitized {stem}-error.log.")
        raise SystemExit(result.returncode)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--prefix", default="remote")
    parser.add_argument("--project-ref", default=os.environ.get("SUPABASE_ID", ""))
    args = parser.parse_args()
    ref = args.project_ref.strip()
    if not re.fullmatch(r"[a-z]{20}", ref):
        raise SystemExit("::error::A valid SUPABASE_ID is required; its value is hidden.")
    if not os.environ.get("SUPABASE_ACCESS_TOKEN", "").strip():
        raise SystemExit("::error::SUPABASE_ACCESS_TOKEN is required; its value is hidden.")

    prefix = args.prefix
    if not re.fullmatch(r"[A-Za-z0-9_-]+", prefix):
        raise SystemExit("::error::Invalid audit prefix.")
    run_query(
        "SELECT c.relname AS table_name, c.relrowsecurity AS rls_enabled "
        "FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace "
        "WHERE n.nspname = 'public' AND c.relkind IN ('r', 'p') ORDER BY c.relname",
        f"{prefix}-tables",
        ref,
    )
    tables = read_csv(Path(f"{prefix}-tables.csv"))
    names = [row["table_name"] for row in tables]
    if len(names) != len(set(names)) or any(not IDENTIFIER.fullmatch(name) for name in names):
        raise SystemExit("::error::Unexpected public table identifier; manual review required.")

    run_query(
        "SELECT c.relname AS table_name, "
        "CASE WHEN a.grantee = 0 THEN 'PUBLIC' ELSE a.grantee::regrole::text END AS grantee, "
        "a.privilege_type FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace "
        "CROSS JOIN LATERAL aclexplode(COALESCE(c.relacl, acldefault('r', c.relowner))) AS a "
        "WHERE n.nspname = 'public' AND c.relkind IN ('r', 'p') "
        "ORDER BY c.relname, grantee, a.privilege_type",
        f"{prefix}-grants",
        ref,
    )
    run_query(
        "SELECT version, "
        "md5(COALESCE(array_to_string(statements, E'\\n'), '')) AS statements_md5 "
        "FROM supabase_migrations.schema_migrations ORDER BY version",
        f"{prefix}-history",
        ref,
    )
    run_query(
        "SELECT p.oid::regprocedure::text AS signature, p.prosecdef AS security_definer, "
        "COALESCE(array_to_string(p.proconfig, ','), '') AS settings, "
        "COALESCE(p.proacl::text, '') AS acl "
        "FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace "
        "WHERE n.nspname = 'public' ORDER BY signature",
        f"{prefix}-routines",
        ref,
    )
    run_query(
        "SELECT e.extname, n.nspname AS schema_name "
        "FROM pg_catalog.pg_extension e "
        "JOIN pg_catalog.pg_namespace n ON n.oid = e.extnamespace "
        "WHERE e.extname IN ('uuid-ossp', 'pgcrypto') ORDER BY e.extname",
        f"{prefix}-uuid-extensions",
        ref,
    )
    run_query(
        "SELECT n.nspname AS schema_name, p.proname AS function_name, "
        "pg_catalog.pg_get_function_identity_arguments(p.oid) AS arguments "
        "FROM pg_catalog.pg_proc p "
        "JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace "
        "WHERE p.proname IN ('uuid_generate_v4', 'gen_random_uuid') "
        "ORDER BY schema_name, function_name, arguments",
        f"{prefix}-uuid-functions",
        ref,
    )
    run_query(
        "SELECT c.relname AS table_name, a.attname AS column_name, "
        "pg_catalog.format_type(a.atttypid, a.atttypmod) AS data_type, "
        "COALESCE(pg_catalog.pg_get_expr(d.adbin, d.adrelid), '') AS default_expression "
        "FROM pg_catalog.pg_class c "
        "JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace "
        "JOIN pg_catalog.pg_attribute a ON a.attrelid = c.oid "
        "LEFT JOIN pg_catalog.pg_attrdef d ON d.adrelid = c.oid AND d.adnum = a.attnum "
        "WHERE n.nspname = 'public' AND c.relkind IN ('r', 'p') "
        "AND a.attnum > 0 AND NOT a.attisdropped "
        "AND (a.attname = 'id' OR COALESCE(pg_catalog.pg_get_expr(d.adbin, d.adrelid), '') "
        "ILIKE '%uuid_generate_v4%') ORDER BY c.relname, a.attname",
        f"{prefix}-uuid-defaults",
        ref,
    )
    run_query(
        "SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check "
        "FROM pg_policies WHERE schemaname = 'public' ORDER BY tablename, policyname",
        f"{prefix}-policies",
        ref,
    )

    relations = [f"public.{name}" for name in names] + ["auth.users"]
    selects = []
    for relation in relations:
        schema, table = relation.split(".")
        if not IDENTIFIER.fullmatch(schema) or not IDENTIFIER.fullmatch(table):
            raise SystemExit("::error::Unsafe relation in count inventory.")
        literal = relation.replace("'", "''")
        selects.append(
            f"SELECT '{literal}' AS relation, "
            f"(SELECT count(*) FROM {schema}.{table}) AS row_count"
        )
    run_query("\nUNION ALL\n".join(selects) + "\nORDER BY relation", f"{prefix}-counts", ref)
    run_query(
        "SELECT (SELECT count(*) FROM storage.buckets) AS bucket_count, "
        "(SELECT count(*) FROM storage.objects) AS object_count",
        f"{prefix}-storage-counts",
        ref,
    )
    run_query(
        "SELECT id, public FROM storage.buckets ORDER BY id",
        f"{prefix}-storage-buckets",
        ref,
    )

    counts = {row["relation"]: int(row["row_count"]) for row in read_csv(Path(f"{prefix}-counts.csv"))}
    missing_counts = set(relations) - counts.keys()
    if missing_counts:
        raise SystemExit("::error::The exact-count inventory was incomplete; apply is forbidden.")
    storage_rows = read_csv(Path(f"{prefix}-storage-counts.csv"))
    if len(storage_rows) != 1:
        raise SystemExit("::error::Storage count inventory was incomplete; apply is forbidden.")
    bucket_count = int(storage_rows[0]["bucket_count"])
    object_count = int(storage_rows[0]["object_count"])

    blocking = {
        relation: count
        for relation, count in counts.items()
        if count and FIXED_CONFIG_COUNTS.get(relation) != count
    }
    if object_count:
        blocking["storage.objects"] = object_count
    data_present = bool(blocking)

    grants = read_csv(Path(f"{prefix}-grants.csv"))
    history = read_csv(Path(f"{prefix}-history.csv"))
    rls_enabled = sum(row["rls_enabled"].strip().lower() == "true" for row in tables)
    lines = [
        f"Hosted public tables: {len(names)}; RLS enabled: {rls_enabled}/{len(names)}.",
        f"Hosted migration history rows: {len(history)}.",
        f"Auth users: {counts['auth.users']}; Storage buckets: {bucket_count}; Storage objects: {object_count}.",
        "Exact public/Auth counts: " + ", ".join(f"{relation}={counts[relation]}" for relation in relations),
        "Fixed configuration allowance: public.monetization_catalog must contain exactly 22 rows; it is not user content.",
        "Apply-blocking data: " + (", ".join(f"{key}={value}" for key, value in sorted(blocking.items())) if blocking else "none"),
    ]
    extensions = read_csv(Path(f"{prefix}-uuid-extensions.csv"))
    uuid_functions = read_csv(Path(f"{prefix}-uuid-functions.csv"))
    uuid_defaults = read_csv(Path(f"{prefix}-uuid-defaults.csv"))
    lines.append(
        "UUID extensions: "
        + (", ".join(f"{row['schema_name']}.{row['extname']}" for row in extensions) or "none")
    )
    lines.append(
        "UUID functions: "
        + (
            ", ".join(
                f"{row['schema_name']}.{row['function_name']}({row['arguments']})"
                for row in uuid_functions
            )
            or "none"
        )
    )
    def default_names(rows: list[dict[str, str]]) -> str:
        return ", ".join(f"public.{row['table_name']}.{row['column_name']}" for row in rows) or "none"

    uuid_v4_defaults = [row for row in uuid_defaults if "uuid_generate_v4" in row["default_expression"].lower()]
    random_uuid_defaults = [
        row for row in uuid_defaults
        if "gen_random_uuid" in row["default_expression"].lower()
        and "uuid_generate_v4" not in row["default_expression"].lower()
    ]
    missing_uuid_defaults = [
        row for row in uuid_defaults
        if row["data_type"].lower() == "uuid" and not row["default_expression"]
    ]
    lines.append(
        f"UUID defaults using uuid_generate_v4 ({len(uuid_v4_defaults)}): "
        + default_names(uuid_v4_defaults)
    )
    lines.append(
        f"UUID defaults using gen_random_uuid ({len(random_uuid_defaults)}): "
        + default_names(random_uuid_defaults)
    )
    lines.append(
        f"UUID id columns without defaults ({len(missing_uuid_defaults)}): "
        + default_names(missing_uuid_defaults)
    )
    for role in ("anon", "authenticated", "service_role"):
        granted = {
            row["table_name"]
            for row in grants
            if row["grantee"] == role and row["privilege_type"] == "SELECT"
        }
        missing = sorted(set(names) - granted)
        lines.append(f"{role} SELECT missing ({len(missing)}): " + (", ".join(missing) if missing else "none"))
    disabled = sorted(row["table_name"] for row in tables if row["rls_enabled"].strip().lower() != "true")
    lines.append("Tables without RLS: " + (", ".join(disabled) if disabled else "none"))

    report = "\n".join(lines) + "\n"
    Path(f"{prefix}-access-summary.txt").write_text(report)
    Path(f"{prefix}-data-present.txt").write_text("true" if data_present else "false")
    for line in lines:
        print("::notice::" + line)
    github_output = os.environ.get("GITHUB_OUTPUT")
    if github_output:
        with open(github_output, "a") as output:
            output.write(f"data_present={'true' if data_present else 'false'}\n")
    github_summary = os.environ.get("GITHUB_STEP_SUMMARY")
    if github_summary:
        with open(github_summary, "a") as summary:
            summary.write("\n### Read-only hosted inventory\n\n```text\n" + report + "```\n")


if __name__ == "__main__":
    main()

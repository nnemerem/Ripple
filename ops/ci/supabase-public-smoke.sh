#!/usr/bin/env bash
# Read-only Supabase Auth/Data API smoke check for CI.
# Requires SUPABASE_URL and SUPABASE_ANON_KEY in the environment. Never prints
# credential values or response rows.
set -euo pipefail

: "${SUPABASE_URL:?SUPABASE_URL is required}"
: "${SUPABASE_ANON_KEY:?SUPABASE_ANON_KEY is required}"

base_url="${SUPABASE_URL%/}"
key_format=legacy-jwt
if [[ "$SUPABASE_ANON_KEY" == sb_publishable_* ]]; then
  key_format=publishable
fi
printf 'Public Supabase key format: %s (value hidden).\n' "$key_format"

# Auth health is public; the apikey header also checks that the gateway accepts
# the configured project credential without exposing it in process output.
curl --fail --silent --show-error \
  --connect-timeout 10 --max-time 30 \
  --output /dev/null \
  -H "apikey: $SUPABASE_ANON_KEY" \
  "$base_url/auth/v1/health"

request_profiles() {
  local mode="$1"
  local output_file="$2"
  local -a headers=(-H "apikey: $SUPABASE_ANON_KEY")

  # Opaque publishable keys are not JWTs. Current Supabase guidance sends them
  # on apikey only. Legacy anon JWTs normally use both headers. If a project
  # gateway behaves differently, the caller retries once with the other mode.
  if [ "$mode" = "both" ]; then
    headers+=(-H "Authorization: Bearer $SUPABASE_ANON_KEY")
  fi

  curl --silent --show-error \
    --connect-timeout 10 --max-time 30 \
    --output "$output_file" \
    --write-out '%{http_code}' \
    "$base_url/rest/v1/profiles?select=id&limit=1" \
    "${headers[@]}"
}

primary_mode=apikey
fallback_mode=both
if [ "$key_format" = "legacy-jwt" ]; then
  primary_mode=both
  fallback_mode=apikey
fi

primary_code=$(request_profiles "$primary_mode" /tmp/sparrow-smoke-primary.json)
success_file=/tmp/sparrow-smoke-primary.json
if [ "$primary_code" != "200" ]; then
  fallback_code=$(request_profiles "$fallback_mode" /tmp/sparrow-smoke-fallback.json)
  if [ "$fallback_code" = "200" ]; then
    success_file=/tmp/sparrow-smoke-fallback.json
    printf 'Data API check passed with the alternate %s header mode.\n' "$fallback_mode"
  else
    python3 - "$primary_mode" "$primary_code" "$fallback_mode" "$fallback_code" <<'PY'
import json
import sys

primary_mode, primary_code, fallback_mode, fallback_code = sys.argv[1:]
categories = set()
for path in ('/tmp/sparrow-smoke-primary.json', '/tmp/sparrow-smoke-fallback.json'):
    try:
        with open(path) as handle:
            payload = json.load(handle)
    except (OSError, ValueError):
        continue
    if not isinstance(payload, dict):
        continue
    # Classify only; never print response text, which could echo request data.
    text = ' '.join(
        str(payload.get(key, ''))
        for key in ('message', 'error', 'error_description', 'hint', 'details')
    ).lower()
    if 'jwt' in text:
        categories.add('JWT validation')
    if 'api key' in text or 'apikey' in text or 'api-key' in text:
        categories.add('API key validation')
    if 'permission' in text or 'row-level' in text or 'rls' in text:
        categories.add('role/RLS authorization')

print(
    f'Data API header checks failed: {primary_mode}=HTTP {primary_code}, '
    f'{fallback_mode}=HTTP {fallback_code}.'
)
if categories:
    print('::notice::Non-secret error categories: ' + ', '.join(sorted(categories)) + '.')
PY
    echo "::error::Supabase Data API check failed (${primary_mode} HTTP ${primary_code}, ${fallback_mode} HTTP ${fallback_code}). For HTTP 401, verify that SUPABASE_URL and SUPABASE_ANON_KEY are the current public pair for the same project; never substitute SUPABASE_SECRET_KEY. For HTTP 404, review and apply the pending migrations first."
    exit 1
  fi
fi

python3 - "$success_file" <<'PY'
import json
import sys

with open(sys.argv[1]) as handle:
    payload = json.load(handle)
if not isinstance(payload, list):
    raise SystemExit('::error::Supabase Data API returned an unexpected non-list response.')
print('Auth health and profiles Data API checks passed; response rows were not printed.')
PY

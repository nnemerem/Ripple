#!/usr/bin/env bash
# Start Sparrow with local Supabase credentials without writing them into source.
# Usage: ./scripts/local_dev.sh [flutter run arguments...]
set -euo pipefail

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter SDK was not found on PATH." >&2
  exit 1
fi

SUPABASE_URL=${SUPABASE_URL:-}
SUPABASE_ANON_KEY=${SUPABASE_ANON_KEY:-}

if [[ -z "$SUPABASE_URL" ]]; then
  read -r -p "Supabase project URL: " SUPABASE_URL
fi
if [[ -z "$SUPABASE_ANON_KEY" ]]; then
  read -r -s -p "Supabase anon key: " SUPABASE_ANON_KEY
  printf '\n'
fi

if [[ ! "$SUPABASE_URL" =~ ^https://[^/]+$ ]]; then
  echo "Enter a valid HTTPS Supabase project URL without a trailing path." >&2
  exit 1
fi
if [[ -z "$SUPABASE_ANON_KEY" ]]; then
  echo "A Supabase anon key is required." >&2
  exit 1
fi

flutter pub get
exec flutter run \
  --dart-define="SUPABASE_URL=$SUPABASE_URL" \
  --dart-define="SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY" \
  "$@"

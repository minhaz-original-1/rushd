#!/usr/bin/env bash
# .env (ওয়েব অ্যাপের) থেকে dart-define JSON বানায় — মান কখনো ছাপায় না।
# ব্যবহার: bash scripts/inject-env.sh  →  .dart-define.json তৈরি হয়।
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="$HOME/workspace/rushd-standalone/.env"
OUT="$ROOT/.dart-define.json"
URL="$(grep -E '^VITE_SUPABASE_URL=' "$ENV_FILE" | cut -d= -f2-)"
KEY="$(grep -E '^VITE_SUPABASE_ANON_KEY=' "$ENV_FILE" | cut -d= -f2-)"
if [ -z "$URL" ] || [ -z "$KEY" ]; then
  echo "ERROR: .env-এ SUPABASE_URL/ANON_KEY পাওয়া যায়নি" >&2
  exit 1
fi
python3 - "$URL" "$KEY" "$OUT" <<'PY'
import json, sys
url, key, out = sys.argv[1], sys.argv[2], sys.argv[3]
with open(out, 'w') as f:
    json.dump({"SUPABASE_URL": url, "SUPABASE_ANON_KEY": key}, f)
print("wrote", out, "(values not shown)")
PY

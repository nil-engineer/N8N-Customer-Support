#!/usr/bin/env bash
# Cleans JSON files downloaded from the n8n editor and saves copies in workflows/.
# Needs: jq 1.6+ and private-values.txt (never commit that file).
set -euo pipefail
src="${1:-$HOME/Desktop/n8n-raw}"
[ -f private-values.txt ] || { echo "Run this from the folder that has private-values.txt" >&2; exit 1; }
ls "$src"/*.json >/dev/null 2>&1 || { echo "No JSON files found in $src" >&2; exit 1; }
mkdir -p workflows

for f in "$src"/*.json; do
  out="workflows/$(basename "$f")"
  jq --rawfile map private-values.txt '
    ($map | gsub("\r"; "") | split("\n")
      | map(select(contains("=")) | split("="))) as $pairs
    | del(.shared, .pinData, .staticData, .activeVersion, .meta.instanceId)
    | walk(if type == "string"
           then reduce $pairs[] as $p (.; split($p[0]) | join($p[1]))
           else . end)
  ' "$f" > "$out"
  echo "Cleaned: $out"
done

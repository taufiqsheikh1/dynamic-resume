#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: open.sh <file.html>" >&2
  exit 1
}

file="${1:-}"
[ -n "$file" ] || usage
[ -f "$file" ] || { echo "not found: $file" >&2; exit 1; }

abs="$(cd "$(dirname "$file")" && pwd)/$(basename "$file")"

if command -v termux-open >/dev/null 2>&1; then
  termux-open "$abs"
elif command -v xdg-open >/dev/null 2>&1; then
  xdg-open "$abs"
elif command -v open >/dev/null 2>&1; then
  open "$abs"
else
  echo "Open this file in a browser: $abs"
fi

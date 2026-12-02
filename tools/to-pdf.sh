#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: to-pdf.sh <input.html> [output.pdf]" >&2
  exit 1
}

html="${1:-}"
[ -n "$html" ] || usage
[ -f "$html" ] || { echo "not found: $html" >&2; exit 1; }

out="${2:-${html%.html}.pdf}"
mkdir -p "$(dirname "$out")"

chrome="${CHROME_PATH:-}"
if [ -z "$chrome" ]; then
  for candidate in chromium-browser chromium google-chrome google-chrome-stable chrome; do
    if command -v "$candidate" >/dev/null 2>&1; then
      chrome="$candidate"
      break
    fi
  done
fi

[ -n "$chrome" ] || {
  echo "Chromium/Chrome not found. Install one or set CHROME_PATH." >&2
  exit 1
}

html_abs="$(cd "$(dirname "$html")" && pwd)/$(basename "$html")"
url="file://$(python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1]))' "$html_abs")"

rm -f "$out"

run_chrome() {
  "$chrome" "$@" \
    --headless=new \
    --disable-gpu \
    --no-sandbox \
    --no-pdf-header-footer \
    --virtual-time-budget=5000 \
    --print-to-pdf="$out" \
    "$url"
}

if ! run_chrome 2>/dev/null; then
  # Older Chromium builds do not understand --headless=new.
  rm -f "$out"
  "$chrome" \
    --headless \
    --disable-gpu \
    --no-sandbox \
    --no-pdf-header-footer \
    --virtual-time-budget=5000 \
    --print-to-pdf="$out" \
    "$url"
fi

[ -f "$out" ] || { echo "PDF was not created: $out" >&2; exit 1; }

echo "PDF: $out"

if command -v pdfinfo >/dev/null 2>&1; then
  info="$(pdfinfo "$out" 2>/dev/null || true)"
  pages="$(printf '%s\n' "$info" | awk -F': *' '/^Pages:/ {print $2}')"
  size="$(printf '%s\n' "$info" | awk -F': *' '/^Page size:/ {print $2}')"
  [ -n "$pages" ] && echo "Pages: $pages"
  [ -n "$size" ] && echo "Page size: $size"
  case "$size" in
    *A4*) ;;
    "") ;;
    *) echo "warning: page size is not A4; check @page { size: A4; }" >&2 ;;
  esac
fi

#!/usr/bin/env bash
# Render the active CV to a true A4 preview PDF, measure page spill, and take
# page screenshots on demand.
#
# Fixed paths on purpose: the cv-writer subagent may run only this command.
#
#   bash tools/cv-preview.sh          # render + spill verdict
#   bash tools/cv-preview.sh --shot 2 # 96 dpi PNG of page 2 (vision, on demand)
#   bash tools/cv-preview.sh --clean  # remove preview artifacts
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
active="$root/cvs/active"
html="$active/cv.html"
pdf="$active/preview.pdf"

usage() {
  echo "usage: cv-preview.sh [--shot [page] | --clean]" >&2
  exit 1
}

clean() {
  rm -f "$pdf" "$active"/preview-page*.png
}

pages() {
  pdfinfo "$pdf" 2>/dev/null | awk -F': *' '/^Pages:/ {print $2}'
}

render() {
  [ -f "$html" ] || { echo "not found: $html" >&2; exit 1; }
  bash "$root/tools/to-pdf.sh" "$html" "$pdf"
}

# Print how much of a page the overflow occupies. The last page is rasterized
# at 72 dpi and its ink span is measured with PIL; the bottom 5% is ignored so
# page numbers and footers in the margin do not count as content.
spill() {
  local n tmp img
  n="$(pages)"
  [ -n "$n" ] || { echo "could not read the page count from $pdf" >&2; return 1; }

  if [ "$n" -eq 1 ]; then
    echo "Page fill: 0.0%  ->  total 1.00 page"
    echo "Verdict: single page"
    return 0
  fi

  tmp="$(mktemp -d)"
  pdftoppm -f "$n" -l "$n" -r 72 -gray -png "$pdf" "$tmp/page" >/dev/null 2>&1 || true
  img="$(find "$tmp" -name 'page*.png' | head -n 1)"
  if [ -z "$img" ]; then
    rm -rf "$tmp"
    echo "could not rasterize page $n" >&2
    return 1
  fi

  python3 - "$img" "$n" <<'PY'
import sys
from PIL import Image

img, pages = sys.argv[1], int(sys.argv[2])
im = Image.open(img).convert("L")
w, h = im.size

# Ignore the bottom 5%: page numbers and footers live in the margin.
cut = int(h * 0.95)
mask = im.crop((0, 0, w, cut)).point(lambda p: 255 if p < 245 else 0)
box = mask.getbbox()
fill = 0.0 if box is None else (box[3] - box[1]) / h
total = (pages - 1) + fill

print(f"Page {pages} fill: {fill * 100:.1f}%  ->  total {total:.2f} pages")
if total <= 1.20:
    print("Verdict: within 120% - compress to one page")
elif pages == 2:
    print("Verdict: over 120% - DO NOT COMPRESS, design page 2")
else:
    print("Verdict: multi-page - DO NOT COMPRESS, design the remaining pages")
PY

  rm -rf "$tmp"
}

case "${1:-}" in
  --clean)
    clean
    echo "removed preview artifacts"
    ;;
  --shot)
    render
    page="${2:-1}"
    case "$page" in ''|*[!0-9]*) usage ;; esac
    n="$(pages)"
    [ "$page" -le "$n" ] || { echo "page $page does not exist (PDF has $n)" >&2; exit 1; }
    tmp="$(mktemp -d)"
    pdftoppm -f "$page" -l "$page" -r 96 -gray -png "$pdf" "$tmp/shot" >/dev/null 2>&1 || true
    img="$(find "$tmp" -name '*.png' | head -n 1)"
    if [ -z "$img" ]; then
      rm -rf "$tmp"
      echo "could not rasterize page $page" >&2
      exit 1
    fi
    out="$active/preview-page$page.png"
    mv "$img" "$out"
    rm -rf "$tmp"
    echo "screenshot: $out"
    ;;
  "")
    render
    spill
    ;;
  *)
    usage
    ;;
esac

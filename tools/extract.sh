#!/usr/bin/env bash
set -euo pipefail

f="${1:-}"
[ -n "$f" ] || { echo "usage: extract.sh <file>" >&2; exit 1; }
[ -f "$f" ] || { echo "not found: $f" >&2; exit 1; }

ext="${f##*.}"
case "$ext" in
  pdf|PDF)
    if command -v pdftotext >/dev/null 2>&1; then
      pdftotext -layout "$f" -
    else
      echo "pdftotext not found; install poppler-utils or paste the text." >&2
      exit 1
    fi
    ;;
  docx|DOCX)
    if command -v pandoc >/dev/null 2>&1; then
      pandoc -t plain "$f"
    elif command -v unzip >/dev/null 2>&1; then
      unzip -p "$f" word/document.xml \
        | sed -e 's/<w:p[^>]*>/\n/g' -e 's/<w:tab[^>]*>/\t/g' -e 's/<[^>]*>//g'
    else
      echo "unzip not found; install unzip or paste the text." >&2
      exit 1
    fi
    ;;
  html|htm|HTML|HTM|md|MD|txt|TXT)
    cat "$f"
    ;;
  *)
    echo "unsupported file type: .$ext" >&2
    echo "supported: pdf, docx, html, md, txt" >&2
    exit 1
    ;;
esac

#!/usr/bin/env bash
# Open an HTML file in the browser.
#
# Why not just termux-open?
#   termux-open broadcasts a file:// URI to the Termux app, which cannot hand a
#   local file URI to a modern browser. The broadcast still exits 0, so the
#   command looks successful while nothing opens. Serving the file over
#   http://127.0.0.1 sidesteps that entirely and works on every Android version.
set -euo pipefail

usage() {
  echo "usage: open.sh <file.html>" >&2
  exit 1
}

file="${1:-}"
[ -n "$file" ] || usage
[ -f "$file" ] || { echo "not found: $file" >&2; exit 1; }

dir="$(cd "$(dirname "$file")" && pwd)"
name="$(basename "$file")"

# URL-encode the filename (spaces, etc.) so the browser requests it correctly.
urlpath="$(python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1]))' "$name")"

state="${TMPDIR:-/tmp}/opencode-open"
mkdir -p "$state"
key="$(printf '%s' "$dir" | md5sum | cut -c1-12)"
port_file="$state/$key.port"
log_file="$state/$key.log"

serves() {
  curl -fsS -o /dev/null --max-time 2 "http://127.0.0.1:$1/$urlpath" 2>/dev/null
}

# Reuse a server that is already serving this directory.
port=""
if [ -f "$port_file" ]; then
  candidate="$(cat "$port_file" 2>/dev/null || true)"
  if [ -n "$candidate" ] && serves "$candidate"; then
    port="$candidate"
  fi
fi

# Otherwise start one on a free port.
if [ -z "$port" ]; then
  port="$(python3 -c 'import socket; s = socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1]); s.close()')"

  if command -v setsid >/dev/null 2>&1; then
    setsid nohup python3 -m http.server "$port" --bind 127.0.0.1 --directory "$dir" >"$log_file" 2>&1 &
  else
    nohup python3 -m http.server "$port" --bind 127.0.0.1 --directory "$dir" >"$log_file" 2>&1 &
  fi

  ready=""
  for _ in $(seq 1 20); do
    if serves "$port"; then
      ready=1
      break
    fi
    sleep 0.25
  done

  if [ -z "$ready" ]; then
    echo "could not serve $dir on port $port (see $log_file)" >&2
    exit 1
  fi

  echo "$port" >"$port_file"
fi

url="http://127.0.0.1:$port/$urlpath"

if command -v termux-open-url >/dev/null 2>&1; then
  termux-open-url "$url"
elif command -v xdg-open >/dev/null 2>&1; then
  xdg-open "$url"
elif command -v open >/dev/null 2>&1; then
  open "$url"
else
  echo "Open this URL in a browser: $url" >&2
  exit 1
fi

echo "opened $url"

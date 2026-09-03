#!/usr/bin/env bash
#
# Puts the local server behind a public HTTPS address, and writes a
# dart-defines file pointing at it.
#
# Both platforms refuse plain HTTP by default — Android blocks cleartext at
# targetSdk 28 and above, and iOS App Transport Security does the same — so a
# real phone cannot talk to http://<your-laptop>:8080 at all. This is the
# short way round that, without configuring either platform to accept
# cleartext or deploying anything.
#
#   ./scripts/tunnel.sh                 # assumes the server is on :8080
#   ./scripts/tunnel.sh 3000            # or wherever
#
# The address is new every run, which is why the file it writes is ignored by
# git. Leave this running; Ctrl-C takes the tunnel down.

set -euo pipefail

PORT="${1:-8080}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE="$ROOT/dart_defines.json"
TARGET="$ROOT/dart_defines.tunnel.json"

if ! command -v cloudflared >/dev/null 2>&1; then
  echo "cloudflared is not installed. brew install cloudflared" >&2
  exit 1
fi

if ! curl -sf -m 3 "http://localhost:$PORT/health" >/dev/null 2>&1; then
  echo "Nothing is answering on :$PORT." >&2
  echo "Start the server first:  cd server && npm run dev" >&2
  exit 1
fi

LOG="$(mktemp -t closeeye-tunnel)"
cloudflared tunnel --url "http://localhost:$PORT" --no-autoupdate >"$LOG" 2>&1 &
TUNNEL=$!

cleanup() {
  kill "$TUNNEL" 2>/dev/null || true
  rm -f "$LOG"
}
trap cleanup EXIT INT TERM

printf 'opening a tunnel to :%s' "$PORT"
URL=""
for _ in $(seq 1 60); do
  URL="$(grep -oE 'https://[a-z0-9-]+\.trycloudflare\.com' "$LOG" | head -1 || true)"
  [ -n "$URL" ] && break
  if ! kill -0 "$TUNNEL" 2>/dev/null; then
    echo
    echo "cloudflared stopped before it gave us an address:" >&2
    tail -20 "$LOG" >&2
    exit 1
  fi
  printf '.'
  sleep 1
done
echo

if [ -z "$URL" ]; then
  echo "No address after 60s. What cloudflared said:" >&2
  tail -20 "$LOG" >&2
  exit 1
fi

python3 - "$SOURCE" "$TARGET" "$URL" <<'PY'
import json, sys

source, target, url = sys.argv[1], sys.argv[2], sys.argv[3]
with open(source) as f:
    defines = json.load(f)
defines['CLOSEEYE_API'] = url
with open(target, 'w') as f:
    json.dump(defines, f, indent=2)
    f.write('\n')
PY

if ! curl -sf -m 15 "$URL/health" >/dev/null 2>&1; then
  echo "The tunnel is up but $URL/health did not answer." >&2
  echo "It sometimes needs a few more seconds; try it in a browser." >&2
fi

cat <<EOF

  reachable at  $URL
  wrote         dart_defines.tunnel.json

  Run the app against it, on a real phone or an emulator:

      flutter run --dart-define-from-file=dart_defines.tunnel.json

  Codes still print in the terminal running the server.
  Ctrl-C here takes the tunnel down; the address will not come back.

EOF

wait "$TUNNEL"

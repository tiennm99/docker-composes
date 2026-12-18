#!/usr/bin/env bash
# Starts ttyd behind basic auth; each URL ?arg= opens its own tmux session.
set -euo pipefail

: "${TTYD_PASSWORD:?set TTYD_PASSWORD}"

# Keep the password out of the shells ttyd starts.
credential="${TTYD_USERNAME:-ubuntu}:${TTYD_PASSWORD}"
unset TTYD_PASSWORD

cd /workspace
exec ttyd --port 7681 --writable --check-origin --url-arg \
  --credential "$credential" /usr/local/bin/tmux-session

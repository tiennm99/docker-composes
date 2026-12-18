#!/usr/bin/env bash
# Registers ZELLIJ_TOKEN as the web login and starts Zellij's web server.
set -euo pipefail

: "${ZELLIJ_TOKEN:?set ZELLIJ_TOKEN}"

# Allow plain HTTP on all interfaces; TLS is the proxy's job.
config=~/.config/zellij/config.kdl
mkdir -p "${config%/*}"
touch "$config"
if ! grep -q '^dangerously_allow_web_serving_without_a_certificate true' "$config"; then
  printf '\n// Added by the container entrypoint: serve the web client over plain HTTP.\ndangerously_allow_web_serving_without_a_certificate true\n' >> "$config"
fi

# Store the token's hash as the login named "env", replacing an older value
# and signing out its browsers. The hash is hex, so it is safe inside SQL.
zellij web --list-tokens >/dev/null
hash=$(printf '%s' "$ZELLIJ_TOKEN" | sha256sum | cut -d' ' -f1)
unset ZELLIJ_TOKEN
sqlite3 ~/.local/share/zellij/tokens.db <<SQL
DELETE FROM session_tokens WHERE auth_token_hash IN
  (SELECT token_hash FROM tokens WHERE name = 'env' AND token_hash != '$hash');
DELETE FROM tokens WHERE name = 'env' AND token_hash != '$hash';
INSERT OR IGNORE INTO tokens (token_hash, name) VALUES ('$hash', 'env');
SQL
unset hash

cd /workspace
exec zellij web --ip 0.0.0.0 --port 8082

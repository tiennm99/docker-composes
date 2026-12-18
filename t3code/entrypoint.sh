#!/usr/bin/env bash
set -euo pipefail

# Install the t3 CLI into ~/.local/bin on the home volume when it is missing.
if ! command -v t3 >/dev/null 2>&1; then
  curl -fsSL https://t3.codes/install.sh | sh
fi

# T3 Code server on port 3773, on every interface.
exec t3 serve --host 0.0.0.0 --port 3773

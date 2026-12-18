#!/usr/bin/env bash
# Attaches to the tmux session named by the URL's ?arg= (default "main"),
# creating it when missing.
set -euo pipefail

exec tmux new-session -A -s "${1:-main}"

#!/usr/bin/env bash
# Validates every service's compose files and lints all YAML.
set -euo pipefail

cd "$(dirname "$0")/.."
status=0

# Required secrets are blank in .env.example; fill them for the check only.
envfile=$(mktemp)
trap 'rm -f "$envfile"' EXIT

for dir in */; do
  dir=${dir%/}
  for wrong in compose.yml compose.override.yml docker-compose.yml docker-compose.yaml; do
    if [ -f "$dir/$wrong" ]; then
      echo "FAIL $dir: rename $wrong to compose.yaml or compose.override.yaml"
      status=1
    fi
  done
  [ -f "$dir/compose.yaml" ] || continue
  for files in "-f compose.yaml" "-f compose.yaml -f compose.override.yaml"; do
    case $files in *override*) [ -f "$dir/compose.override.yaml" ] || continue ;; esac
    sed -E 's/^([A-Za-z_][A-Za-z0-9_]*)=$/\1=validate-placeholder/' "$dir/.env.example" > "$envfile"
    # shellcheck disable=SC2086
    if ! out=$(cd "$dir" && docker compose --env-file "$envfile" $files config --quiet 2>&1); then
      echo "FAIL $dir ($files)"
      echo "$out"
      status=1
    fi
  done
  for required in .env.example README.md; do
    if [ ! -f "$dir/$required" ]; then
      echo "FAIL $dir: missing $required"
      status=1
    fi
  done
done

yamllint -s . || status=1

[ $status -eq 0 ] && echo "All templates valid."
exit $status

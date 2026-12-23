#!/usr/bin/env bash
set -euo pipefail

port="${PI_ROAM_PORT:-8799}"

# Install or update Pi Roam's latest stable build in home with upstream's
# installer; without a network, start the installed build.
installer=$(mktemp)
if ! { curl -fsSL -o "$installer" https://pi.dev/roam/install.sh \
  && sh "$installer" --yes --no-enroll; }; then
  if ! command -v pi-roam >/dev/null 2>&1; then
    echo "entrypoint: cannot install Pi Roam" >&2
    exit 1
  fi
  echo "entrypoint: cannot update Pi Roam; starting the installed build" >&2
fi
rm -f "$installer"

# Admit the public host with Pi Roam's own flag, or with the bundled plugin on
# a build that lacks the flag.
args=(server --port "$port")
plugin="$HOME/.config/pi/plugins/container-public-host"
rm -rf "$plugin"
if [[ -n "${PI_ROAM_PUBLIC_HOST:-}" ]]; then
  if [[ "$(pi-roam --help 2>&1)" == *--public-host* ]]; then
    args+=(--public-host "$PI_ROAM_PUBLIC_HOST")
  else
    mkdir -p "${plugin%/*}"
    cp -r /usr/local/share/pi-roam/public-host "$plugin"
  fi
fi

# Pi Roam listens on loopback; forward the container's own IPv4 addresses to it.
for address in $(hostname -I); do
  [[ "$address" == *:* ]] && continue
  socat -d0 "TCP-LISTEN:$port,bind=$address,fork,reuseaddr" "TCP:127.0.0.1:$port" &
done

# Pi Roam in the foreground, with the one-time sign-in tokens cut from its log.
exec pi-roam "${args[@]}" > >(sed -u -E 's|(/sign-in/owner/#)[^[:space:]]+|\1<hidden>|g')

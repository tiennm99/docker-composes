#!/usr/bin/env bash
set -euo pipefail

# Install the latest Orca release's AppImage into ~/.local/bin when it differs
# from the installed one, checked against the SHA-256 digest GitHub records for
# the asset. ~/.local/bin/orca-ide.version holds the installed tag.
app="$HOME/.local/bin/orca-ide"
stamp="$app.version"
mkdir -p "$HOME/.local/bin"
case "$(uname -m)" in
  aarch64) asset=orca-linux-arm64.AppImage ;;
  *) asset=orca-linux.AppImage ;;
esac
if release=$(curl -fsSL https://api.github.com/repos/stablyai/orca/releases/latest); then
  tag=$(jq -r .tag_name <<<"$release")
  digest=$(jq -r --arg a "$asset" '.assets[] | select(.name == $a) | .digest' <<<"$release")
  if [[ ! -x "$app" || "$(cat "$stamp" 2>/dev/null)" != "$tag" ]]; then
    if [[ "$digest" != sha256:* ]]; then
      echo "entrypoint: release $tag has no SHA-256 digest for $asset" >&2
      [[ -x "$app" ]] || exit 1
    else
      curl -fsSL -o "$app.part" \
        "https://github.com/stablyai/orca/releases/download/$tag/$asset"
      if ! echo "${digest#sha256:}  $app.part" | sha256sum -c --quiet -; then
        rm -f "$app.part"
        echo "entrypoint: $asset of $tag does not match its SHA-256 digest" >&2
        [[ -x "$app" ]] || exit 1
      else
        chmod +x "$app.part"
        mv "$app.part" "$app"
        echo "$tag" >"$stamp"
        echo "entrypoint: installed Orca $tag"
      fi
    fi
  fi
elif [[ -x "$app" ]]; then
  echo "entrypoint: cannot check the latest Orca release; starting the installed $(cat "$stamp" 2>/dev/null || echo version)" >&2
else
  echo "entrypoint: cannot reach the GitHub API to download Orca" >&2
  exit 1
fi

# orca serve on port 6768, with no pairing link printed on start; advertise
# ORCA_PAIRING_ADDRESS to clients when it is set.
args=(serve --port 6768 --no-pairing)
if [[ -n "${ORCA_PAIRING_ADDRESS:-}" ]]; then
  args+=(--pairing-address "$ORCA_PAIRING_ADDRESS")
fi
exec "$app" "${args[@]}"

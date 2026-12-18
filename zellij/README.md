# zellij

[Zellij](https://zellij.dev)'s web client, a terminal workspace in the browser
whose sessions keep running after the tab closes.

## Run with Docker

```sh
cp .env.example .env   # then set ZELLIJ_TOKEN
docker compose up -d --build
```

Open `http://localhost:8082` and enter `ZELLIJ_TOKEN` at the token prompt.
Tick "Remember me" to stay signed in. `/` lists sessions and starts new ones;
`/<name>` attaches to session `<name>`, creating it if needed.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `zellij` a domain on port 8082.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `zellij` on port 8082.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `ZELLIJ_DEV_PACKAGES` | `build-essential python3 unzip zip xz-utils wget jq openssh-client` | Developer tools baked into the image, space-separated. `none` installs nothing. |
| `ZELLIJ_TOKEN` | required | Web login token. Generate one with `openssl rand -base64 24`. |
| `TZ` | `UTC` | Time zone of the shells, such as `Europe/Berlin`. |
| `ZELLIJ_MEM_LIMIT` | `2g` | Memory cap of `zellij`, swap included. |
| `ZELLIJ_PORT` | `8082` | Host port for the web client (Docker only). |

## Storage

| Volume | Holds |
| --- | --- |
| `zellij-home` | `/home/ubuntu`: Zellij config and login tokens, shell config, tools you install into `~/.local/bin` |
| `zellij-workspace` | `/workspace`, where sessions start |

## Notes

- The image is `ubuntu:26.04` with Zellij's latest release binary, bash, git,
  curl and the SSH client. Shells run as the image's `ubuntu` user (uid 1000)
  without `sudo`. Put other tools in `~/.local/bin`, which is on `PATH` and
  survives a rebuild.
- Zellij is fetched when the image builds. To upgrade, rebuild without the
  build cache, or pass the build argument `ZELLIJ_VERSION` (such as `0.46.1`)
  to pin a release.
- Zellij has no password option, only tokens it stores as SHA-256 hashes in
  `~/.local/share/zellij/tokens.db`. On every start the entrypoint writes the
  hash of `ZELLIJ_TOKEN` there as the token `env`, replacing an older value
  and signing out its browsers. That table is internal to Zellij, so a new
  release may break this; it was checked against 0.46. `zellij web
  --create-token`, `--list-tokens` and `--revoke-token <name>` manage extra
  tokens.
- Zellij refuses plain HTTP beyond `127.0.0.1` unless its config sets
  `dangerously_allow_web_serving_without_a_certificate true`. The entrypoint
  adds that line to `~/.config/zellij/config.kdl` when it is missing, since
  the proxy terminates TLS. Keep the line if you edit the file, and serve the
  client over HTTPS outside a trusted network: the token travels in the
  login request.
- Zellij has no rate limiting, so keep the token long and random.
- Running sessions end when the container restarts; Zellij can resurrect
  their layout.
- **Developer tools.** The image bundles `build-essential`, `python3`,
  `unzip`, `zip`, `xz-utils`, `wget`, `jq`, `openssh-client`, so installs that
  compile native code or unpack archives work out of the box. If you do not
  need them, set `ZELLIJ_DEV_PACKAGES` to `none` (or to only the packages you
  want) and rebuild for a smaller image.

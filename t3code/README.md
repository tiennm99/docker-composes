# t3code

[T3 Code](https://github.com/pingdotgg/t3code) server, which runs coding agents
in a workspace container and is driven from T3 Code's web, desktop and mobile
apps.

## Run with Docker

```sh
cp .env.example .env
docker compose up -d
```

The first start downloads the `t3` CLI, so give it a minute. Then create a
pairing link and open its `Pair URL` in a browser, or paste it into **Add
environment** in the desktop or mobile app:

```sh
docker compose exec t3code t3 auth pairing create --base-url http://localhost:3773 --ttl 10m
```

Install and sign in to the agent CLIs you want from a shell in the container
(`docker compose exec t3code bash`), then restart the container so the server
detects them.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `t3code` an HTTPS domain on port 3773. Create pairing
links from the container's terminal with `--base-url` set to that domain.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add an HTTPS domain for `t3code` on port
3773. Pair as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `T3CODE_DEV_PACKAGES` | `build-essential python3 unzip zip xz-utils wget jq openssh-client` | Developer tools baked into the image, space-separated. `none` installs nothing. |
| `TZ` | `UTC` | Timezone for the shell, logs and commit times. |
| `T3CODE_TELEMETRY_ENABLED` | `true` | Optional. `false` stops product usage events and relay traces. |
| `T3CODE_MEM_LIMIT` | `4g` | Memory cap of `t3code`, swap included; agents and builds run inside it. |
| `T3CODE_HTTP_PORT` | `3773` | Host port for the server (Docker only). |

## Storage

| Volume | Holds |
| --- | --- |
| `t3code-home` | `/home/ubuntu`: the `t3` CLI and its versions, T3 Code's state and paired devices, agent CLIs and their logins, tools you install |
| `t3code-workspace` | `/workspace`: the repositories the agents work on |

## Notes

- Upstream ships no image, so the `Dockerfile` builds one from `ubuntu:26.04`
  with a shell and git, and `entrypoint.sh` runs upstream's installer
  into home when `t3` is missing. Update with `t3 update` in a shell, then
  restart the container.
- The pairing code is the only barrier in front of the port, and pairing gives
  a shell inside the container (the container user has no `sudo`). Serve it over HTTPS
  and treat an unused `Pair URL` as a password. Every start also logs a working
  link, so keep the logs private. Revoke access under **Settings → Sharing &
  access** or with `t3 auth session list` and `t3 auth session revoke <id>`.
- The link the server logs uses the container's own address, which is why
  pairing links are created with `--base-url`.
- `--host 0.0.0.0` makes the server reachable from outside its container; it
  builds its URLs from the proxy's `Host` and `X-Forwarded-Proto`.
- `hostname:` is fixed so the machine name the apps show stays the same across
  recreates, rather than a new container ID each time.
- `init: true` reaps the processes agents and terminals leave behind, and
  `shm_size: 256m` leaves room for a browser installed into home.
- T3's browser tabs and HTML previews need an AppArmor profile on the host,
  so they do not start in this container; the rest of the app works.
- **Developer tools.** The image bundles `build-essential`, `python3`,
  `unzip`, `zip`, `xz-utils`, `wget`, `jq`, `openssh-client`, so installs that
  compile native code or unpack archives work out of the box. If you do not
  need them, set `T3CODE_DEV_PACKAGES` to `none` (or to only the packages you
  want) and rebuild for a smaller image.

## Installing tools

Only `/home/ubuntu` and `/workspace` survive a rebuild, so install tools into
home from a shell in the container; `~/.local/bin` is already on `PATH`.
Installers that target home work as they are, for example:

```sh
curl -fsSL https://claude.ai/install.sh | bash      # Claude Code
curl -LsSf https://astral.sh/uv/install.sh | sh      # Python via uv
```

Some installers need system packages the image leaves out: fnm (Node.js)
needs `unzip`, and Rust needs a C linker from `build-essential`. Add them to
the `apt-get install` line in the `Dockerfile` and rebuild.

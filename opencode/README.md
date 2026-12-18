# opencode

[OpenCode](https://opencode.ai), an AI coding agent, served headless with its
web UI behind a password.

## Run with Docker

```sh
cp .env.example .env   # then set OPENCODE_PASSWORD
docker compose up -d --build
```

Open `http://localhost:4096`; the sign-in page offers "Use password", which
takes `OPENCODE_PASSWORD` (API clients use Basic auth as user `opencode`). To sign a browser in with
a one-time pairing link instead, ask the server for a code and open
`<url>/auth/connect/<code>` within five minutes:

```sh
docker compose exec opencode sh -c \
  'curl -s -u "opencode:$OPENCODE_PASSWORD" -X POST http://localhost:4096/api/pair'
```

Then connect a model provider, in the web UI or from a shell:

```sh
docker compose exec opencode opencode auth login --server http://localhost:4096
```

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `opencode` a domain on port 4096.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `opencode` on port 4096.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `OPENCODE_VERSION` | `2.6.3` | Release of the upstream image to build on. |
| `OPENCODE_DEV_PACKAGES` | `build-base python3 unzip zip xz wget jq` | Developer tools baked into the image, space-separated. `none` installs nothing. |
| `OPENCODE_PASSWORD` | required | Web UI and API password; the user name is always `opencode`. Generate one with `openssl rand -base64 24`. |
| `TZ` | `UTC` | Time zone of the agent's commands, such as `Europe/Berlin`. |
| `OPENCODE_MEM_LIMIT` | `4g` | Memory cap of `opencode`, swap included. |
| `OPENCODE_PORT` | `4096` | Host port for the web UI (Docker only). |

A provider API key (such as `ANTHROPIC_API_KEY`) can be added under
`environment:` instead of logging in.

## Storage

| Volume | Holds |
| --- | --- |
| `opencode-home` | `/root`: provider logins, config, the session database, caches |
| `opencode-workspace` | `/workspace`, where the agent works |

## Notes

- The agent runs commands in this container, as root like the upstream
  image, with nothing in between. `OPENCODE_PASSWORD` is the only thing
  between the URL and a shell, so keep it long and random and serve it over
  HTTPS.
- The upstream image is the bare `opencode` binary on Alpine. The
  `Dockerfile` adds bash, git, curl and the SSH client, the floor for an
  agent that clones, commits and fetches. Put other tools in
  `~/.local/bin`, which is on `PATH` and survives a rebuild, or add them to
  the `Dockerfile`.
- The version is pinned because upstream publishes release tags only: its
  `latest` tag stopped at the 1.x line. Raise `OPENCODE_VERSION` to a newer
  release from the project's GitHub releases and rebuild to upgrade.
- Give CLI commands in the container `--server http://localhost:4096`;
  without it they start a second, background server. The container's
  `OPENCODE_PASSWORD` signs them in. `opencode pair` has no such flag and
  pairs with that background server, so its links fail here; use
  `/api/pair` as above.
- `--hostname 0.0.0.0 --port 4096` makes the server reachable from outside
  the container; by default it listens on loopback only. If the web UI is
  loaded from another origin, add `--cors <origin>` to `command:`.
- **Developer tools.** The image bundles `build-base`, `python3`, `unzip`,
  `zip`, `xz`, `wget`, `jq`, so installs that compile native code or unpack
  archives work out of the box. If you do not need them, set
  `OPENCODE_DEV_PACKAGES` to `none` (or to only the packages you want) and
  rebuild for a smaller image.

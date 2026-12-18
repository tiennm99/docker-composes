# paseo

[Paseo](https://paseo.sh), a self-hosted daemon and web UI for running coding
agents, with Claude Code, Codex and OpenCode installed.

## Run with Docker

```sh
cp .env.example .env   # then set PASEO_PASSWORD
docker compose up -d --build
```

Open `http://localhost:6767` and enter `PASEO_PASSWORD` when the UI asks for
the daemon connection. Then log in to each agent once, from a shell:

```sh
docker compose exec -u paseo paseo claude
docker compose exec -u paseo paseo codex login
docker compose exec -u paseo paseo opencode auth login
```

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `paseo` a domain on port 6767. Set
`PASEO_HOSTNAMES` to that domain. If the UI asks for a host, enter the domain
with its port, such as `paseo.example.com:443`.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `paseo` on port 6767. Set
`PASEO_HOSTNAMES` to that domain, as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `PASEO_AGENT_PACKAGES` | `@anthropic-ai/claude-code @openai/codex opencode-ai` | npm packages of the agent CLIs baked into the image, space-separated. `none` installs none. |
| `PASEO_DEV_PACKAGES` | `build-essential python3 unzip zip xz-utils wget jq openssh-client` | Developer tools baked into the image, space-separated. `none` installs nothing. |
| `PASEO_PASSWORD` | required | Password for the daemon API and WebSocket. Generate one with `openssl rand -base64 24`. |
| `PASEO_HOSTNAMES` | empty | DNS names allowed to reach the daemon, comma-separated; `.example.com` allows a whole suffix. IPs and `localhost` are always allowed. |
| `PASEO_TRUSTED_PROXIES` | `loopback,uniquelocal` | Proxy addresses whose `X-Forwarded-*` headers are trusted. |
| `TZ` | `UTC` | Time zone of the daemon and agents, such as `Europe/Berlin`. |
| `PASEO_MEM_LIMIT` | `4g` | Memory cap of `paseo`, swap included. |
| `PASEO_PORT` | `6767` | Host port for the web UI (Docker only). |

## Storage

| Volume | Holds |
| --- | --- |
| `paseo-home` | `/home/paseo`: daemon state, agent logins and config (`.claude`, `.codex`, `.config`), tools you install into `~/.local/bin` |
| `paseo-workspace` | `/workspace`, the code the agents work on |

## Notes

- The daemon and its agents run as the image's `paseo` user (uid 1000)
  without `sudo`. Agents can read everything in `/workspace` and every login
  in the home volume, so treat `PASEO_PASSWORD` as the key to all of it and
  serve the UI over HTTPS.
- The static web UI loads without the password, by upstream design; the API
  and WebSocket refuse every request without it, except `/api/health`.
- The agents are installed with `npm install -g` at build time, as upstream's
  Docker guide shows. They sit outside the home volume and `paseo` cannot
  write there, so their own updaters fail: rebuild without the build cache to
  update them. Change `PASEO_AGENT_PACKAGES` to pick other agents.
- `PASEO_TRUSTED_PROXIES` defaults to `loopback,uniquelocal` because the
  proxy on Coolify, Dokploy and most Docker hosts reaches the daemon from a
  private Docker network address. Without it the daemon ignores
  `X-Forwarded-Proto`, tells an HTTPS page to connect over `ws://`, and the
  browser blocks it. Set it to `loopback` when nothing but a local proxy can
  reach the port.
- The image adds `tzdata` and sets `SHELL=/bin/bash`, so Paseo's terminals
  open bash instead of `sh`.
- If the UI keeps showing `localhost:6767` after you enter another address,
  clear the site data for the domain and enter it again.
- **Developer tools.** The image bundles `build-essential`, `python3`,
  `unzip`, `zip`, `xz-utils`, `wget`, `jq`, `openssh-client`, so installs that
  compile native code or unpack archives work out of the box. If you do not
  need them, set `PASEO_DEV_PACKAGES` to `none` (or to only the packages you
  want) and rebuild for a smaller image.

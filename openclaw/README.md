# openclaw

[OpenClaw](https://docs.openclaw.ai), a personal AI agent gateway with a web
Control UI, chat-channel bots and browser automation, from the official image
with Chromium built in.

## Run with Docker

```sh
cp .env.example .env   # then set OPENCLAW_GATEWAY_TOKEN, and OPENCLAW_TRUSTED_PROXIES=127.0.0.1/32
docker compose up -d
```

Open `http://localhost:18789` and connect with the gateway token. Approve each
new browser once from inside the container:

```sh
docker compose exec openclaw node openclaw.mjs devices approve
```

Then add a model provider in the Control UI.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `openclaw` a domain on port 18789. Set
`OPENCLAW_PUBLIC_ORIGIN` to that domain and keep the default
`OPENCLAW_TRUSTED_PROXIES`.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `openclaw` on port 18789.
Set `OPENCLAW_PUBLIC_ORIGIN` to it, as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `OPENCLAW_GATEWAY_TOKEN` | required | Control UI login and the key for every API and WebSocket call; `openssl rand -hex 32`. |
| `OPENCLAW_PUBLIC_ORIGIN` | `http://localhost:18789` | Public origin of the Control UI, scheme included, no trailing slash. |
| `OPENCLAW_TRUSTED_PROXIES` | `172.16.0.0/12` | Address range the reverse proxy connects from, in CIDR form. `127.0.0.1/32` when nothing proxies. |
| `TZ` | `UTC` | Timezone for logs and schedules. |
| `OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, `OPENROUTER_API_KEY` | empty | Optional. Model provider keys, read by their plugins. |
| `TELEGRAM_BOT_TOKEN`, `DISCORD_BOT_TOKEN`, `SLACK_BOT_TOKEN`, `SLACK_APP_TOKEN` | empty | Optional. Chat channels. |
| `OPENCLAW_MEM_LIMIT` | `4g` | Memory cap of `openclaw`, swap included. |
| `OPENCLAW_HTTP_PORT` | `18789` | Host port for the Control UI (Docker only). |

## Storage

| Volume | Holds |
| --- | --- |
| `openclaw-state` | `openclaw.json`, sessions, credentials, agent state |
| `openclaw-workspace` | Files the agent works on |
| `openclaw-secrets` | Auth-profile secrets |

## Notes

- The layout follows upstream's Docker guide and compose file: the same
  gateway command, path variables, volumes, healthcheck and dropped
  capabilities. The `openclaw-cli` companion is left out; run the CLI with
  `docker compose exec openclaw node openclaw.mjs ...`.
- A fresh state volume needs `gateway.mode` set, or the gateway crash-loops.
  The `openclaw-seed` config holds that, the bind, the port and the two proxy
  settings, and the start command copies it into the state volume only when no
  `openclaw.json` exists. After that the file belongs to OpenClaw: edit it in
  the Control UI or with `config set`, and changes survive a redeploy.
  Changing the seed later does not touch an existing volume.
- The seed refers to `${OPENCLAW_PUBLIC_ORIGIN}` and
  `${OPENCLAW_TRUSTED_PROXIES}`, which OpenClaw resolves from the environment
  at load, so changing the variables is enough.
- The gateway answers a request that looks proxied with 403 unless it comes
  from `OPENCLAW_TRUSTED_PROXIES`. On a platform, the proxy connects from
  Docker's address pool, which `172.16.0.0/12` covers on a default Docker
  setup; a host with its own `default-address-pools` needs that range instead.
  On plain Docker, the published port reaches the container from the bridge
  gateway, inside that same range, so a direct visit gets 403 until the range
  is narrowed to `127.0.0.1/32`.
- No model provider is preset. Add one in the Control UI, with `config set`,
  or by uncommenting a provider key.
- `NODE_COMPILE_CACHE` and `OPENCLAW_NO_RESPAWN=1` are what `doctor`
  recommends in a container: Docker already restarts the process.
- `/home/node` as a whole is not mounted: the bundled Chromium lives in
  `/home/node/.cache`, and a volume there would freeze it at the first image's
  version.
- `latest-browser` is the latest stable release with Chromium; upstream
  publishes no major tag.

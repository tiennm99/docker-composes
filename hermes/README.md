# hermes

[Hermes Agent](https://github.com/NousResearch/hermes-agent), an autonomous AI
agent with persistent memory, scheduling and chat-platform gateways, with its
built-in web dashboard.

## Run with Docker

```sh
cp .env.example .env   # then set HERMES_DASHBOARD_PASSWORD and HERMES_DASHBOARD_SECRET
docker compose up -d
```

Open `http://localhost:9119`, sign in with `HERMES_DASHBOARD_USERNAME` and the
password, and pick a model provider in the dashboard.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `hermes` a domain on port 9119. Set
`HERMES_DASHBOARD_PUBLIC_URL` to that domain.

Upstream does not recommend password login on the open internet; on a public
domain, put an access policy in front of it, or use one of upstream's other
sign-in providers. To have the proxy's HTTPS reflected in `Secure` sign-in
cookies, add the proxy's address under `dashboard.trusted_proxies` in
`config.yaml` in the `hermes-data` volume.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `hermes` on port 9119.
Set `HERMES_DASHBOARD_PUBLIC_URL` to it.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `HERMES_DASHBOARD_PASSWORD` | required | Dashboard password. |
| `HERMES_DASHBOARD_SECRET` | required | Signs dashboard sessions. At least 16 bytes; `openssl rand -hex 32`. Keep it stable. |
| `HERMES_DASHBOARD_USERNAME` | `hermes` | Dashboard user name. |
| `HERMES_DASHBOARD_PUBLIC_URL` | `http://localhost:9119` | Full public URL of the dashboard. |
| `HERMES_MEM_LIMIT` | `4g` | Memory cap of `hermes`, swap included. |
| `HERMES_HTTP_PORT` | `9119` | Host port for the dashboard (Docker only). |

## Storage

| Volume | Holds |
| --- | --- |
| `hermes-data` | `/opt/data`, the Hermes home: `config.yaml`, `.env`, sessions, memory, skills, logs and the agent's files |

## Notes

- The layout follows upstream's Docker guide: one container, `gateway run` as
  the command, and `HERMES_DASHBOARD=1` so the image's supervisor also runs the
  dashboard on port 9119.
- The dashboard refuses to start on a non-loopback bind without an auth
  provider, so the password is required. Upstream calls the password provider
  fit for trusted networks and suggests OAuth or OIDC for a public domain.
- Without `HERMES_DASHBOARD_SECRET` each restart would sign sessions with a new
  key. A value shorter than 16 bytes stops the password provider from loading.
- `HERMES_DASHBOARD_PUBLIC_URL` tells the dashboard the address it is served
  from; upstream adds it to the hosts and WebSocket origins the dashboard
  accepts, so set it to the real domain behind a proxy.
- Model providers, keys and chat platforms (Telegram and others) are set in the
  dashboard, which writes them to `/opt/data/config.yaml` and `/opt/data/.env`.
  Nothing is preset. Hermes reads keys from that file, not the container
  environment, so set them there rather than in the platform's variables.
- From a shell in the container, `/opt/hermes/.venv/bin/hermes config set <key>
  <value>` then `/opt/hermes/.venv/bin/hermes gateway restart` does the same.
- The `hermes` user is uid 10000; the image fixes the volume's ownership at
  start.
- `latest` moves on stable releases; upstream publishes no major tag.

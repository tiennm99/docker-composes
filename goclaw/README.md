# goclaw

[GoClaw](https://docs.goclaw.sh), a multi-tenant AI agent gateway with model
providers, chat channels, agent teams and a web dashboard, backed by
PostgreSQL with pgvector.

## Run with Docker

```sh
cp .env.example .env   # then set POSTGRES_PASSWORD and the two GoClaw secrets
docker compose up -d
```

Generate the secrets with `openssl rand -hex 16` for `GOCLAW_GATEWAY_TOKEN`
and `openssl rand -hex 32` for `GOCLAW_ENCRYPTION_KEY`. Open
`http://localhost:18790`, sign in with the gateway token, and add a model
provider in the dashboard.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `goclaw` a domain on port 18790.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `goclaw` on port 18790.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `POSTGRES_PASSWORD` | required | Database password, used by `db` and `goclaw`. It sits in a connection URL, so use URL-safe characters (hex is fine). |
| `GOCLAW_GATEWAY_TOKEN` | required | Bearer token for the API and the dashboard login. |
| `GOCLAW_ENCRYPTION_KEY` | required | AES-256-GCM key for provider keys stored in the database, 32 bytes as 64 hex characters. Never change it once a key is stored. |
| `GOCLAW_AUTO_UPGRADE` | `true` | Apply schema migrations on start. |
| `GOCLAW_OWNER_IDS` | empty | Optional. Comma-separated user IDs that get the owner role when they sign in with the gateway token. |
| `GOCLAW_TRACE_VERBOSE` | `0` | Optional. `1` logs full LLM request and response bodies. |
| `GOCLAW_MEM_LIMIT` | `2g` | Memory cap of `goclaw`, swap included. |
| `GOCLAW_DB_MEM_LIMIT` | `1g` | Memory cap of `db`, swap included. |
| `GOCLAW_HTTP_PORT` | `18790` | Host port for the dashboard and API (Docker only). |

## Storage

| Volume | Holds |
| --- | --- |
| `db-data` | PostgreSQL data, under `18/docker`: tenants, sessions, encrypted provider keys, semantic memory |
| `goclaw-data` | `config.json`, skills and runtime packages |
| `goclaw-workspace` | Files the agents work on, also mounted as the `goclaw` user's `~/.goclaw` |

## Notes

- `compose.yaml` is upstream's default merge (base file plus the PostgreSQL
  overlay) flattened into one file, since the platforms deploy a single file
  and run no scripts. The one-shot `upgrade` service is left out;
  `GOCLAW_AUTO_UPGRADE` does its job on start.
- The gateway token is the only thing between the domain and agents that run
  tools, so it is required; upstream allows an empty one for loopback-only
  development.
- `GOCLAW_CONFIG` and `GOCLAW_SKILLS_DIR` point into `goclaw-data`; the image
  defaults sit outside any volume and would be lost on redeploy.
- Model providers are added in the dashboard: their URL and key live in the
  database, the key encrypted. Nothing is preset.
- `ghcr.io/nextlevelbuilder/goclaw:full` carries every runtime the skills use
  (Python, Node, pandoc and more). The plain tag installs them on first use.
  Upstream publishes no major tag; `full` follows the newest stable build.
- The capability, `no-new-privileges`, `noexec` tmpfs and pid limits are
  upstream's own hardening. The entrypoint needs `SETUID`, `SETGID` and
  `CHOWN` to install packages as root and then drop to the `goclaw` user.
- `extra_hosts` maps `host.docker.internal` to the host, so an agent can reach
  a service running there.
- `pgvector/pgvector:pg18` keeps its major pinned: a new major cannot read an
  existing data directory without a dump and restore.

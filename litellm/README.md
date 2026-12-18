# litellm

[LiteLLM](https://docs.litellm.ai/) proxy: one OpenAI-compatible endpoint in
front of many LLM providers, with virtual keys, spend tracking and an admin
UI, backed by PostgreSQL.

## Run with Docker

```sh
cp .env.example .env   # then set LITELLM_MASTER_KEY, LITELLM_SALT_KEY and POSTGRES_PASSWORD
docker compose up -d
```

Generate the keys with `echo "sk-$(openssl rand -hex 32)"`. Open
`http://localhost:4000/ui`, log in as `admin` with the master key, and add
models and provider keys there. The API is at `http://localhost:4000/v1`.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `litellm` a domain on port 4000.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `litellm` on port 4000.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `LITELLM_MASTER_KEY` | required | Admin API key and default UI password; must start with `sk-`. |
| `LITELLM_SALT_KEY` | required | Encrypts provider keys stored in the database; never change it once set. |
| `POSTGRES_PASSWORD` | required | Database password, used by `db` and `litellm`. It sits inside `DATABASE_URL`, so use URL-safe characters, such as `openssl rand -hex 24`. |
| `STORE_MODEL_IN_DB` | `True` | Keep models added in the UI in PostgreSQL. |
| `UI_USERNAME` | `admin` | Optional. Admin UI user. |
| `UI_PASSWORD` | required if uncommented | Optional. Admin UI password in place of the master key. |
| `LITELLM_LOG` | `INFO` | Optional. Log level. |
| `OPENAI_API_KEY`, `ANTHROPIC_API_KEY` | unset | Optional. Provider keys the config references as `os.environ/<NAME>`. |
| `LITELLM_MEM_LIMIT` | `2g` | Memory cap of `litellm`, swap included. |
| `LITELLM_DB_MEM_LIMIT` | `1g` | Memory cap of `db`, swap included. |
| `LITELLM_PORT` | `4000` | Host port for the API and UI (Docker only). |

## Storage

| Volume | Holds |
| --- | --- |
| `db-data` | PostgreSQL data, under `18/docker`: keys, teams, budgets, spend logs and UI-added models |

## Notes

- The proxy config is written inline as the `litellm-config` entry in
  `compose.yaml` and mounted at `/app/config.yaml`. It starts with no models;
  add them in the UI, or edit the config there with provider keys named as
  `os.environ/<NAME>` and the matching variable uncommented.
- Without a salt key LiteLLM encrypts stored provider keys with the master
  key, so rotating the master key would make them unreadable. The salt key
  keeps the two apart.
- `ghcr.io/berriai/litellm-database` is the image variant with the Prisma
  client for PostgreSQL; `main-stable` is upstream's stable tag. Migrations
  run on start.
- `postgres:18-alpine` keeps its major pinned: a new major cannot read an
  existing data directory without a dump and restore.

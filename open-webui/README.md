# open-webui

[Open WebUI](https://docs.openwebui.com/), a self-hosted chat interface with
users, chat history and document search, for Ollama or any OpenAI-compatible
API.

## Run with Docker

```sh
cp .env.example .env   # then set WEBUI_SECRET_KEY (openssl rand -hex 32)
docker compose up -d
```

Open `http://localhost:3000`. The first account to sign up becomes the admin,
so create it right after the first start, before anyone else can reach the
page; this matters most on a public Coolify or Dokploy domain. Then turn off
sign-up under **Admin Panel > Settings > General**, or uncomment
`ENABLE_SIGNUP` and set it to `false`.
Add a model provider under **Admin Panel > Settings > Connections**, or
uncomment `OLLAMA_BASE_URL`, or `OPENAI_API_BASE_URL` and `OPENAI_API_KEY`,
in `compose.yaml` and set them before the first start.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `open-webui` a domain on port 8080. Uncomment
`WEBUI_URL` in `compose.yaml` and set it to that domain.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `open-webui` on port
8080. Uncomment `WEBUI_URL` and set it to the domain.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `WEBUI_SECRET_KEY` | required | Signs login sessions and encrypts stored secrets. Keep it stable. |
| `WEBUI_URL` | unset | Optional. Public URL, used in links and for OAuth callbacks. |
| `OLLAMA_BASE_URL` | unset | Optional. Ollama server, such as `http://ollama:11434`. |
| `OPENAI_API_BASE_URL` | unset | Optional. OpenAI-compatible API, ending in `/v1`. |
| `OPENAI_API_KEY` | unset | Optional. Key for `OPENAI_API_BASE_URL`. |
| `ENABLE_SIGNUP` | `true` | Optional. `false` closes sign-up once the admin exists. |
| `OPEN_WEBUI_MEM_LIMIT` | `4g` | Memory cap of `open-webui`, swap included. |
| `OPEN_WEBUI_PORT` | `3000` | Host port for the web UI (Docker only). |

The optional variables are commented out in `compose.yaml`; uncomment a line
to use it. Any other setting from Open WebUI's environment reference can be
added under `environment:`.

## Storage

| Volume | Holds |
| --- | --- |
| `open-webui-data` | SQLite database, uploads, vector database and downloaded embedding models |

## Notes

- `WEBUI_SECRET_KEY` is required: without it the image generates a key
  outside the data volume, so each recreated container logs everyone out and
  cannot read secrets saved with the old key.
- No provider is set by default. Left unset, Open WebUI looks for Ollama at
  `host.docker.internal:11434`, which `extra_hosts` maps to the Docker host,
  so an Ollama running on the host works with no setting. Set
  `OLLAMA_BASE_URL` for an Ollama in another container or on another machine.
- Most settings are copied into the database on the first start and read
  from there afterwards, so changing an environment variable later does not
  override a value already saved; change it in the admin UI instead.
- The first start downloads the local embedding model, so the health check
  allows two minutes.
- Upstream publishes no major tag; `latest` is the same image as its
  documented `main` tag.

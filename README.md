# docker-composes

Ready-to-run Docker Compose templates for self-hosted services. Each one runs
with plain `docker compose`, and deploys on [Coolify](https://coolify.io) and
[Dokploy](https://dokploy.com) without editing its files. A service that needs
a non-HTTP port (VPN, torrent peers, Git over SSH) also needs that port
published on the platform; its README says which.

## Quick start

```sh
git clone https://github.com/tiennm99/docker-composes.git
cd docker-composes/gitea
cp .env.example .env   # then fill in the required values
docker compose up -d
```

Each service's README lists its variables, ports and storage.

## How a template is laid out

```
<service>/
  compose.yaml           # the service; no published ports
  compose.override.yaml  # published ports, for a plain Docker host
  .env.example           # every variable, with defaults
  README.md
```

- **Plain Docker:** `docker compose up -d` reads both files, so the ports in
  `compose.override.yaml` are published. Change a port with its
  `<NAME>_PORT` variable.
- **Coolify:** create a Docker Compose resource pointing at
  `<service>/compose.yaml`, set the variables, and give the main service a
  domain. The proxy routes it; no port is published on the host.
- **Dokploy:** create a Compose service with `<service>/compose.yaml`, set
  the variables, and add a domain for the main service.

Coolify and Dokploy read only `compose.yaml`, so the override never applies
there.

## Conventions

- Every setting is a `${VAR:-default}` variable. Secrets are left empty in
  `.env.example`, and Compose refuses to start until you set them.
- Defaults are upstream's own or neutral (`UTC`, `example.com`).
- Every container has `restart: unless-stopped` and a memory cap from a
  `<NAME>_MEM_LIMIT` variable.
- Data lives in named volumes.
- Only a proxy container mounts the Docker or containerd socket, and it
  allows read calls only: `dockerproxy` for the Docker API, `containerdproxy`
  for the containerd API. Services that need either go through it.

## Services

| Service | What it is |
| --- | --- |
| [alloy](alloy/) | Grafana Alloy shipping host and container metrics and logs to Grafana Cloud or any Prometheus and Loki endpoint |
| [cloudflared](cloudflared/) | Cloudflare Tunnel connector that exposes services without inbound ports |
| [code-server](code-server/) | VS Code in the browser with a persistent home and workspace |
| [couchbase](couchbase/) | Couchbase Server Community Edition, a single-node document database |
| [couchdb](couchdb/) | CouchDB set up as an Obsidian Self-hosted LiveSync server |
| [diun](diun/) | Notifies when the images of running containers have updates, through a read-only Docker API proxy |
| [gitea](gitea/) | Gitea Git service with PostgreSQL |
| [gitea-mirror](gitea-mirror/) | Mirrors a GitHub account's repositories into a Gitea instance and keeps them in sync |
| [gitlab](gitlab/) | GitLab Community Edition, the all-in-one self-hosted Git platform with CI |
| [goclaw](goclaw/) | GoClaw multi-tenant AI agent gateway with dashboard, backed by PostgreSQL and pgvector |
| [guacamole](guacamole/) | Apache Guacamole browser remote desktop with PostgreSQL |
| [hermes](hermes/) | Hermes Agent, an autonomous AI agent with memory, scheduling, chat gateways and a web dashboard |
| [karakeep](karakeep/) | Bookmark and read-it-later app with optional AI tagging and full-text search |
| [litellm](litellm/) | OpenAI-compatible proxy for many LLM providers, with virtual keys and spend tracking |
| [netdata](netdata/) | Netdata host and container monitoring with a read-only Docker proxy |
| [nextcloud](nextcloud/) | File sync and share with calendar, contacts and office apps, on PostgreSQL and Redis |
| [obsidian](obsidian/) | Obsidian desktop in the browser, from the LinuxServer image |
| [ollama](ollama/) | Ollama local LLM server, CPU by default |
| [open-webui](open-webui/) | Open WebUI chat interface for Ollama or OpenAI-compatible APIs |
| [openclaw](openclaw/) | OpenClaw personal AI agent gateway with Control UI, chat bots and built-in Chromium |
| [opencloud](opencloud/) | OpenCloud file sync and share in one container, with no database |
| [opencode](opencode/) | OpenCode AI coding agent, served headless with its web UI behind a password |
| [orca](orca/) | Headless Orca server for running coding agents, driven from the browser, desktop or mobile app |
| [owncloud](owncloud/) | ownCloud Classic file sync and share, with MariaDB and Redis |
| [paseo](paseo/) | Paseo daemon and web UI for running coding agents (Claude Code, Codex, OpenCode) |
| [pi-roam](pi-roam/) | Pi Roam, a shared browser workspace for coding agents and the apps they build (alpha) |
| [qbittorrent](qbittorrent/) | qBittorrent with its web UI and VueTorrent, login set from the environment |
| [seafile](seafile/) | Seafile file sync and share with MariaDB and Redis |
| [selkies](selkies/) | Selkies reference Ubuntu desktop with Firefox and Chrome in the browser |
| [t3code](t3code/) | T3 Code server running coding agents in a workspace, driven from its web, desktop and mobile apps |
| [traffmonetizer](traffmonetizer/) | Traffmonetizer client that shares unused bandwidth for pay |
| [ttyd](ttyd/) | Browser terminal: tmux served by ttyd behind basic auth |
| [webtop](webtop/) | LinuxServer Webtop, a full Linux desktop in the browser |
| [wg-easy](wg-easy/) | WireGuard VPN server with a web UI for clients and QR codes |
| [zellij](zellij/) | Zellij web client, a browser terminal workspace behind a login token |

## Contributing

Run `./scripts/validate.sh` before opening a pull request; it checks every
template with `docker compose config` and `yamllint`.

## License

[Apache-2.0](LICENSE)

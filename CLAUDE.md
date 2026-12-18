# docker-composes

Public, generic Docker Compose templates. One directory per service. Every
template runs with plain `docker compose` and deploys unchanged on Coolify and
Dokploy. The repo is public: keep every file free of anyone's personal hosts,
domains, IPs, accounts, emails, tokens and paths.

## Service layout

```
<service>/
  compose.yaml           # the service, platform-ready, no published ports
  compose.override.yaml  # published ports for a plain Docker host
  .env.example          # every variable, generic values
  README.md             # what it is, how to run it, variables, storage
  Dockerfile, ...       # only when the service builds its own image
```

- `compose.yaml` is the file Coolify and Dokploy deploy. Both call Compose with
  `-f compose.yaml`, so they never read the override.
- `compose.override.yaml` holds only `ports:` entries, each as
  `"${<NAME>_PORT:-<default>}:<container port>"`; with more than one port,
  or when `<NAME>_PORT` is a variable the image itself reads, add the role:
  `<NAME>_HTTP_PORT`, `<NAME>_SSH_PORT`. Plain `docker compose up -d`
  merges it on its own. A service with nothing to publish has no override.
- An optional extra (a sidecar, a tunnel) goes in `compose.<extra>.yaml`, which
  the README shows how to add with `-f` or `COMPOSE_FILE`. No `profiles:`.
- A file a container needs at a fixed path is written inline as a top-level
  `configs:` entry with `content:`; Coolify does not copy repository files
  for bind mounts. A service that needs its own image keeps a Dockerfile and a
  local `build:`.

## compose.yaml rules

- Name the files `compose.yaml` and `compose.override.yaml`, the names the
  Compose specification prefers; Compose loads both on its own.
- The main service is named after its image (a short clear name when the
  image name is generic: `owncloud` for `owncloud/server`). A supporting
  container is named for its role: `db`, `cache`, `search`, `worker`,
  `cron`, `init`, `browser`, `dockerproxy`, `proxy`.
- Volumes are named volumes, `<service>-<what it holds>` (`gitea-data`,
  `db-data`). No bind mounts of host paths unless the service is for the host
  (monitoring agents).
- No `ports:`, `container_name:` or `networks:`.
- Every long-running container sets `restart: unless-stopped` (a one-off
  `init` job sets `restart: "no"`), and
  `mem_limit`/`memswap_limit` from one `${<NAME>_MEM_LIMIT:-<default>}`,
  where `<NAME>` is the directory, plus the role for a supporting container
  (`GITEA_DB_MEM_LIMIT`). Defaults are generous for the service, not tuned to
  one host.
- Prefer each tool's official image, on a major tag when upstream publishes
  one, else `latest`. Pin a database major (a new major cannot read old data).
- Add a `healthcheck:` when the image has a cheap way to check itself, and
  `depends_on: condition: service_healthy` on what needs it.

## Variables and secrets

- Every user choice is `${VAR:-default}`; a secret with no safe default is
  `${VAR:?set VAR in .env}`.
- `environment:` order: must-have first (secrets, URLs, uid/gid), then
  should-have (timezone, workspace), then optional, which stay commented out
  as `# KEY: ${KEY:-default}`. Related variables stay together.
- `.env.example` lists every variable in the order compose first reads it, with
  generic values: the service name, `example.com` hosts, `UTC`, or empty.
  Required secrets stay empty, so Compose refuses to start until the user
  sets them; never a placeholder password. Commented in compose means
  commented in `.env.example`.
- Never name a variable after something a shell already exports (`HOSTNAME`,
  `USER`, `HOME`, `PATH`).
- Defaults are upstream's own or neutral. Models, providers and other
  personal wiring are left unset.

## Security

- No container mounts the host's Docker or containerd socket, except a proxy
  that allows only read calls. A service that needs the Docker API reaches it
  through `dockerproxy` (`tecnativa/docker-socket-proxy`); one that needs the
  containerd API reaches it through `containerdproxy` (Envoy with an RBAC
  filter that allows only the gRPC methods it names).
- No `privileged: true` unless the service cannot work without it, and its
  README says why.

## Workspace services

A service someone works inside (an editor, a coding agent, a desktop) gets
`<service>-home` for the user's home and `<service>-workspace` mounted at
`/workspace`, owned by the container user. It installs what it needs to run,
a shell and git, plus common developer tools from a `DEV_PACKAGES` build arg
(`<NAME>_DEV_PACKAGES` in compose, `none` installs nothing): a C toolchain,
`python3`, archive tools, `wget`, `jq` and an SSH client, so native builds
work out of the box. Users install other tools into the home volume.

## Comments and READMEs

- A comment in a compose file, Dockerfile or script says what a block does in
  a line or two. Reasons go in the README.
- A service README is self-contained and short, in this order: one-line
  description, `## Run with Docker`, `## Coolify`, `## Dokploy`,
  `## Variables` (table), `## Storage` (table), then `## Notes` for choices
  that need a reason. A how-to section that fits none of these (such as
  installing tools) may follow `## Notes`. It never links to another service or to root files.
- The root `README.md` is the index: shared conventions and one row per
  service. Adding a service means adding its row.

## Checks

Run before every push, from the repo root:

```sh
./scripts/validate.sh
```

It runs `docker compose config` on every service, with and without the
override, using `.env.example`, and `yamllint`. CI runs the same script.

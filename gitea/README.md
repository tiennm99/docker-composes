# gitea

[Gitea](https://about.gitea.com/), a self-hosted Git service, backed by
PostgreSQL.

## Run with Docker

```sh
cp .env.example .env   # then set POSTGRES_PASSWORD
docker compose up -d
```

Open `http://localhost:3000` and finish the first-run setup; the database
fields are already filled in, and the first account becomes the admin.
Until that is done, whoever opens the page first can claim it, so do it right after the first start, before the port or a domain is reachable from outside. Clone over SSH on port `2222`.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `gitea` a domain on port 3000. Set `GITEA_ROOT_URL`
to that domain, with a trailing slash. The proxy carries HTTP only: for SSH
clones, publish port 22 of `gitea` on host port `GITEA_SSH_PORT`, which the
clone URLs show, or clone over HTTPS.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `gitea` on port 3000.
Set `GITEA_ROOT_URL` to it. SSH needs a published port, as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `POSTGRES_PASSWORD` | required | Database password, used by `db` and `gitea`. |
| `GITEA_ROOT_URL` | `http://localhost:3000/` | Public URL with trailing slash; clone URLs and redirects use it. |
| `GITEA_SSH_DOMAIN` | `localhost` | Host shown in SSH clone URLs. |
| `GITEA_SSH_PORT` | `2222` | Host port for SSH, and the port shown in SSH clone URLs. |
| `GITEA_DISABLE_REGISTRATION` | `false` | Optional. `true` closes sign-up; admins create users. |
| `GITEA_REQUIRE_SIGNIN_VIEW` | `false` | Optional. `true` hides every page and clone from anonymous visitors. |
| `GITEA_MEM_LIMIT` | `4g` | Memory cap of `gitea`, swap included. |
| `GITEA_DB_MEM_LIMIT` | `1g` | Memory cap of `db`, swap included. |
| `GITEA_HTTP_PORT` | `3000` | Host port for the web UI (Docker only). |

Any other Gitea setting can be added as `GITEA__<section>__<KEY>`.

## Storage

| Volume | Holds |
| --- | --- |
| `db-data` | PostgreSQL data, under `18/docker` |
| `gitea-data` | Repositories, Gitea config and state |

## Notes

- `postgres:18-alpine` keeps its major pinned: a new major cannot read an
  existing data directory without a dump and restore. From 18 the data lives
  in `/var/lib/postgresql/18/docker`, so the volume mounts at
  `/var/lib/postgresql` and a later major can sit beside it.

# guacamole

[Apache Guacamole](https://guacamole.apache.org/), remote desktops (RDP, VNC,
SSH) in the browser, with users and connections stored in PostgreSQL.

## Run with Docker

```sh
cp .env.example .env   # then set POSTGRES_PASSWORD and GUACAMOLE_ADMIN_PASSWORD
docker compose up -d
```

Open `http://localhost:8080` and log in as `guacadmin` with
`GUACAMOLE_ADMIN_PASSWORD`. The default `guacadmin` password from upstream's
schema is replaced on the first start.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `guacamole` a domain on port 8080.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `guacamole` on port 8080.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `POSTGRES_PASSWORD` | required | Database password, used by `db` and `guacamole`. |
| `GUACAMOLE_ADMIN_PASSWORD` | required | Password of the `guacadmin` account, set when the database is first created. Later changes go through the web UI. |
| `GUACAMOLE_WEBAPP_CONTEXT` | `ROOT` | Path of the web app. `ROOT` serves it at `/`; `guacamole` gives upstream's `/guacamole/`. |
| `GUACAMOLE_MEM_LIMIT` | `1g` | Memory cap of `guacamole`, swap included. |
| `GUACAMOLE_GUACD_MEM_LIMIT` | `1g` | Memory cap of `guacd`; each open session uses some. |
| `GUACAMOLE_DB_MEM_LIMIT` | `1g` | Memory cap of `db`. |
| `GUACAMOLE_INIT_MEM_LIMIT` | `512m` | Memory cap of the one-off `init` job. |
| `GUACAMOLE_PORT` | `8080` | Host port for the web UI (Docker only). |

Any other Guacamole property can be added to `guacamole` as an environment
variable, as upstream's Docker guide describes.

## Storage

| Volume | Holds |
| --- | --- |
| `db-init` | The generated schema script, rewritten by `init` on every start |
| `db-data` | PostgreSQL data, under `18/docker` |

## Notes

- `init` runs upstream's `initdb.sh --postgresql`, the schema step from the
  official guide, and exits. `db` loads that script only when its data
  directory is empty, so later starts leave existing data alone. `init` has
  `restart: "no"` because it is a one-off job.
- To reach a machine running on the Docker host itself, use the hostname
  `host.docker.internal`; `guacd` maps it to the host.
- The images stay on `1.6.0`, the newest release. Upstream publishes no major
  tag, and its `latest` tag is rebuilt continuously rather than matching a
  release.
- `postgres:18-alpine` keeps its major pinned: a new major cannot read an
  existing data directory without a dump and restore. From 18 the data lives
  in `/var/lib/postgresql/18/docker`, so the volume mounts at
  `/var/lib/postgresql`.
- A schema upgrade between Guacamole releases is manual: apply the new
  release's PostgreSQL upgrade script to `db` before switching the image tag.

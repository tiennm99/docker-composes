# seafile

[Seafile](https://www.seafile.com/) Community Edition, file sync and share
with web, desktop and mobile clients, backed by MariaDB and Redis.

## Run with Docker

```sh
cp .env.example .env   # then set the passwords and JWT_PRIVATE_KEY
docker compose up -d
```

`JWT_PRIVATE_KEY` needs at least 32 characters (`openssl rand -hex 32`). The
first start creates the databases and the admin account, which takes a
minute or two. Open `http://127.0.0.1:8000` and log in with
`INIT_SEAFILE_ADMIN_EMAIL` and `INIT_SEAFILE_ADMIN_PASSWORD`.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `seafile` a domain on port 80. Set
`SEAFILE_SERVER_HOSTNAME` to that host, without the scheme, and
`SEAFILE_SERVER_PROTOCOL` to `https`.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `seafile` on port 80.
Set `SEAFILE_SERVER_HOSTNAME` and `SEAFILE_SERVER_PROTOCOL` as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `JWT_PRIVATE_KEY` | required | Shared secret for Seafile's internal tokens, 32+ characters. |
| `SEAFILE_MYSQL_DB_PASSWORD` | required | Password of the `seafile` database user. |
| `INIT_SEAFILE_MYSQL_ROOT_PASSWORD` | required | MariaDB root password; the first start uses it to create the user and databases. |
| `INIT_SEAFILE_ADMIN_EMAIL` | `me@example.com` | Admin login, first start only. |
| `INIT_SEAFILE_ADMIN_PASSWORD` | required | Admin password, first start only. |
| `SEAFILE_SERVER_HOSTNAME` | `127.0.0.1:8000` | Public host, with a port when it is not the scheme's default. Builds every link. |
| `SEAFILE_SERVER_PROTOCOL` | `http` | `https` when a TLS proxy is in front. |
| `REDIS_PASSWORD` | empty | Optional Redis password, used by `cache` and `seafile`. |
| `TIME_ZONE` | `UTC` | Server time zone. |
| `SEAFILE_LOG_TO_STDOUT` | `true` | Logs to the container output instead of only to files in `/shared`. |
| `ENABLE_SEAFDAV` | `false` | Optional. `true` serves WebDAV at `/seafdav`. |
| `CSRF_TRUSTED_ORIGINS` | unset | Optional. Extra origins allowed to post forms, when the UI is reached under more than one host. |
| `SEAFILE_MEM_LIMIT` | `2g` | Memory cap of `seafile`, swap included. |
| `SEAFILE_DB_MEM_LIMIT` | `1g` | Memory cap of `db`. |
| `SEAFILE_CACHE_MEM_LIMIT` | `256m` | Memory cap of `cache`. |
| `SEAFILE_PORT` | `8000` | Host port for the web UI (Docker only). Keep it in step with `SEAFILE_SERVER_HOSTNAME`. |

The optional variables are commented out in `compose.yaml`; uncomment a line
to use it.

## Storage

| Volume | Holds |
| --- | --- |
| `seafile-data` | Libraries, configuration and logs |
| `db-data` | The ccnet, seafile and seahub databases |
| `cache-data` | Nothing kept; Redis runs without persistence, and the named volume stops Docker creating an anonymous one |

## Notes

- Based on upstream's 14.0 Docker setup, without its bundled Caddy: the
  platform proxy, or the published port, serves the UI.
- `SEAFILE_SERVER_HOSTNAME` must contain a dot: Seafile's setup rejects
  `localhost`, so the plain Docker default is `127.0.0.1:8000`. Open the UI
  at exactly that address; links and uploads are built from it on every
  start, so a host or port change takes effect on restart.
- The `INIT_*` variables act only on the first start. Changing them later
  does not change the admin account or the database root password.
- SeaDoc is off (`ENABLE_SEADOC=false`) because it needs its own container
  and proxy paths; upstream turns it on with its extra compose file. The
  notification server, metadata server, Seafile AI and thumbnail server are
  off as upstream ships them; each also needs its own container and proxy
  path.
- `seafileltd/seafile-mc:14.0-latest` follows the 14.0 line; Seafile
  publishes no plain major tag. A major upgrade runs database migrations, so
  back up both data volumes first.
- `mariadb:10.11` is the version upstream's compose pins.
  `MARIADB_AUTO_UPGRADE` runs `mariadb-upgrade` after a minor update. A data
  directory cannot move back to an older major.
- `redis:8` holds only cache, so a version change loses nothing.

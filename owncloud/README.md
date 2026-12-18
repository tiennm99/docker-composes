# owncloud

[ownCloud](https://owncloud.com/) Classic, a file sync and share server
with web, desktop and mobile clients, backed by MariaDB and Redis.

## Run with Docker

```sh
cp .env.example .env   # then set OWNCLOUD_DB_PASSWORD and OWNCLOUD_ADMIN_PASSWORD
docker compose up -d
```

The first start installs ownCloud and creates the admin account, which takes
a minute. Open `http://localhost:8080` and log in as `admin` with
`OWNCLOUD_ADMIN_PASSWORD`.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `owncloud` a domain on port 8080. Set
`OWNCLOUD_DOMAIN` to that host without the scheme and `OWNCLOUD_PROTOCOL` to
`https`.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `owncloud` on port 8080.
Set `OWNCLOUD_DOMAIN` and `OWNCLOUD_PROTOCOL` as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `OWNCLOUD_DB_PASSWORD` | required | Database password, used by `db` and `owncloud`. |
| `OWNCLOUD_DB_MEM_LIMIT` | `1g` | Memory cap of `db`, swap included. |
| `OWNCLOUD_CACHE_MEM_LIMIT` | `256m` | Memory cap of `cache`, swap included. |
| `OWNCLOUD_ADMIN_PASSWORD` | required | Password of the admin account, read on first start only. |
| `OWNCLOUD_DOMAIN` | `localhost:8080` | Host the browser uses, with the port when it is not 80 or 443. ownCloud refuses requests for any other host. |
| `OWNCLOUD_PROTOCOL` | `http` | `https` behind a TLS proxy, so links and redirects use it. |
| `OWNCLOUD_ADMIN_USERNAME` | `admin` | Name of the admin account, read on first start only. |
| `OWNCLOUD_MEM_LIMIT` | `2g` | Memory cap of `owncloud`, swap included. |
| `OWNCLOUD_PORT` | `8080` | Host port for the web UI (Docker only). |

Any other image setting can be added as an `OWNCLOUD_*` variable on
`owncloud`, as the image documents.

## Storage

| Volume | Holds |
| --- | --- |
| `db-data` | MariaDB data: users, shares and file metadata |
| `cache-data` | Redis file locks and cache, rebuilt after a restart |
| `owncloud-data` | User files, apps and `config.php` |

## Notes

- `owncloud/server:11` follows the 11.x line. Upstream's guide asks for a
  full version pin, but Docker Hub publishes `11` as a moving tag; pin a full
  version yourself if you want every upgrade to be a deliberate change.
  Avoid `latest`, which still points at 10.x.
- Every start runs `occ upgrade` when ownCloud is already installed, so a new
  image is migrated on the next deploy. Back up `db-data` and `owncloud-data`
  first.
- `mariadb:10.11` and `redis:7` are the versions upstream's compose uses;
  10.11 is the newest MariaDB ownCloud supports. `MARIADB_AUTO_UPGRADE` runs
  `mariadb-upgrade` after a patch update. A MariaDB data directory cannot go
  back to an older major.
- The MariaDB root password is random and never needed: ownCloud uses its own
  account. The database credentials are stored when the volume is first
  created, so changing `OWNCLOUD_DB_PASSWORD` later breaks the connection
  instead of changing the password.
- Admin credentials are read only by the first install. Change them later in
  the web UI or with `occ user:resetpassword`.

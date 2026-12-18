# nextcloud

[Nextcloud](https://nextcloud.com/) file sync and share, with calendar,
contacts and office apps, backed by PostgreSQL and Redis.

## Run with Docker

```sh
cp .env.example .env   # then set NEXTCLOUD_ADMIN_PASSWORD and POSTGRES_PASSWORD
docker compose up -d
```

The first start installs Nextcloud, which takes a minute or two. Open
`http://localhost:8080` and log in with `NEXTCLOUD_ADMIN_USER` /
`NEXTCLOUD_ADMIN_PASSWORD`. To reach it by another name or IP, add that host
to `NEXTCLOUD_TRUSTED_DOMAINS` before the first start.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `nextcloud` a domain on port 80. Set
`NEXTCLOUD_TRUSTED_DOMAINS` to that host, without scheme. Set
`OVERWRITEPROTOCOL=https`, `OVERWRITECLIURL` to the full URL, and
`TRUSTED_PROXIES` to the proxy's network (the private ranges
`10.0.0.0/8 172.16.0.0/12 192.168.0.0/16` cover any Docker network), so links
stay on HTTPS and Nextcloud sees the real client IP.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `nextcloud` on port 80.
Set `NEXTCLOUD_TRUSTED_DOMAINS` and the proxy variables as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `NEXTCLOUD_ADMIN_PASSWORD` | required | Admin password, used by the first-start install only. |
| `POSTGRES_PASSWORD` | required | Database password, used by `db` and the first-start install. |
| `NEXTCLOUD_ADMIN_USER` | `admin` | Admin user, created by the first-start install. |
| `NEXTCLOUD_TRUSTED_DOMAINS` | `localhost` | Space-separated hosts Nextcloud answers to; others get an "untrusted domain" page. |
| `OVERWRITEPROTOCOL` | empty | `https` behind a TLS proxy, for generated links and redirects. |
| `OVERWRITECLIURL` | empty | Public URL, such as `https://nextcloud.example.com`, used by background jobs and `occ`. |
| `TRUSTED_PROXIES` | empty | Space-separated proxy addresses or CIDRs allowed to set `X-Forwarded-*`. |
| `PHP_MEMORY_LIMIT` | `512M` | PHP `memory_limit`. |
| `PHP_UPLOAD_LIMIT` | `512M` | PHP upload and post size limit. |
| `NEXTCLOUD_MEM_LIMIT` | `2g` | Memory cap of `nextcloud`, swap included. |
| `NEXTCLOUD_CRON_MEM_LIMIT` | `1g` | Memory cap of `cron`, swap included. |
| `NEXTCLOUD_DB_MEM_LIMIT` | `1g` | Memory cap of `db`, swap included. |
| `NEXTCLOUD_CACHE_MEM_LIMIT` | `256m` | Memory cap of `cache`, swap included. |
| `NEXTCLOUD_PORT` | `8080` | Host port for the web UI (Docker only). |

The admin, database and trusted-domain variables are read only by the
first-start install. Change them later in the admin UI or with `occ`.

## Storage

| Volume | Holds |
| --- | --- |
| `nextcloud-html` | Nextcloud code, apps, `config.php` and user files |
| `db-data` | PostgreSQL data, under `18/docker` |
| `cache-data` | Redis locks and cache, rebuilt after a restart |

## Notes

- `APACHE_DISABLE_REWRITE_IP=1` turns off Apache's own client IP rewrite,
  leaving it to Nextcloud and `TRUSTED_PROXIES`. Without a proxy it changes
  nothing.
- `cron` runs the image's `/cron.sh`, which calls `cron.php` every five
  minutes, the background job mode Nextcloud recommends. It mounts the same
  volume at the same path as `nextcloud`, and switches background jobs to
  Cron on its first run.
- `nextcloud:35-apache` follows one major: Nextcloud upgrades one major at a
  time, so moving to the next one is a deliberate tag change.
- `postgres:18-alpine` keeps its major pinned: a new major cannot read an
  existing data directory without a dump and restore. From 18 the data lives
  in `/var/lib/postgresql/18/docker`, so the volume mounts at
  `/var/lib/postgresql`.
- Office editing needs an app from the app store plus an external document
  server, both set up in the admin UI.

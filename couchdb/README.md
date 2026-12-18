# couchdb

[Apache CouchDB](https://couchdb.apache.org/), a document database with HTTP
replication, set up as a sync server for the Obsidian
[Self-hosted LiveSync](https://github.com/vrtmrz/obsidian-livesync) plugin.

## Run with Docker

```sh
cp .env.example .env   # then set COUCHDB_PASSWORD
docker compose up -d
curl -u admin:<password> http://localhost:5984/_up
```

The last command returns `{"status":"ok",...}`. In Obsidian, install
Self-hosted LiveSync and point it at the server's URL with the same login
and a database name of your choice; the plugin creates the database.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `couchdb` a domain on port 5984.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `couchdb` on port 5984.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `COUCHDB_USER` | `admin` | Admin user name; the plugin logs in with it too. |
| `COUCHDB_PASSWORD` | required | Admin password. |
| `COUCHDB_CORS_ORIGINS` | `app://obsidian.md,capacitor://localhost,http://localhost` | Origins allowed by CORS: the Obsidian desktop and mobile apps. |
| `COUCHDB_MEM_LIMIT` | `1g` | Memory cap of `couchdb`, swap included. |
| `COUCHDB_PORT` | `5984` | Host port for the HTTP API (Docker only). |

## Storage

| Volume | Holds |
| --- | --- |
| `couchdb-data` | Databases |
| `couchdb-config` | Settings written by the entrypoint and through the API |

## Notes

- The template pulls the official `couchdb:3` image. The settings that
  LiveSync's own setup script applies through the API (single node, a login
  on every request, CORS for the Obsidian apps, large documents and
  requests) are written inline as a `configs:` entry, so no image build or
  init step is needed. It also sets `[cluster] n = 1`, so a single node does
  not try to keep three copies of each database.
- That file lands in `etc/default.d/`. Anything changed later through the
  API goes to `etc/local.d/`, which loads last and wins over it.
- Every request needs a login, the health check included. Without one,
  CouchDB answers `401`.
- Obsidian on mobile connects only over HTTPS with a valid certificate, so
  put the server behind a TLS proxy (a platform domain does this) for mobile
  sync.

# couchbase

[Couchbase Server](https://www.couchbase.com/) Community Edition, a
document database with SQL++ queries, as a single node.

> [!WARNING]
> Until you finish **Setup New Cluster**, the web console has no
> administrator, and whoever opens it first can create one and take the
> node. The override publishes every port on every interface. Finish setup
> right after the first start, before the port or a domain is reachable from
> outside, or bind the ports to `127.0.0.1`.

## Run with Docker

```sh
cp .env.example .env
docker compose up -d
```

Open `http://localhost:8091` and choose **Setup New Cluster** to create the
administrator account, then create a bucket. To keep the ports local, prefix
each with `127.0.0.1:` in `compose.override.yaml`. Applications connect with
`couchbase://localhost`.

## Coolify

Create a Docker Compose resource from this directory and give `couchbase` a
domain on port 8091 for the web console. Clients outside the server need the
service ports themselves, not the proxy: publish 8091-8096 and 11210 of
`couchbase` on the host, with the same numbers on both sides.

## Dokploy

Create a Compose service with this directory's `compose.yaml` and add a
domain for `couchbase` on port 8091 for the web console. As on Coolify,
outside clients need ports 8091-8096 and 11210 published unchanged.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `COUCHBASE_MEM_LIMIT` | `4g` | Memory cap of `couchbase`, swap included. Keep the service quotas chosen at setup below it. |
| `COUCHBASE_PORT` | `8091` | Host port for the web console and cluster REST API (Docker only). |
| `COUCHBASE_VIEWS_PORT` | `8092` | Host port for views (Docker only). |
| `COUCHBASE_QUERY_PORT` | `8093` | Host port for the query service (Docker only). |
| `COUCHBASE_SEARCH_PORT` | `8094` | Host port for full-text search (Docker only). |
| `COUCHBASE_ANALYTICS_PORT` | `8095` | Host port for analytics (Docker only). |
| `COUCHBASE_EVENTING_PORT` | `8096` | Host port for eventing (Docker only). |
| `COUCHBASE_DATA_PORT` | `11210` | Host port for the key-value data service (Docker only). |

## Storage

| Volume | Holds |
| --- | --- |
| `couchbase-data` | Buckets, indexes, cluster config and logs |

## Notes

- `couchbase:community` is Community Edition, free in production for
  clusters of up to five nodes, without XDCR. The untagged image is
  Enterprise Edition, which needs a paid licence in production. Upstream
  publishes no moving major tag for Community, so `community` follows the
  newest Community release.
- SDKs learn the node's service ports from port 8091 and then connect to
  those numbers. Clients outside Docker therefore need each host port equal
  to its container port; change the port variables only for the web console
  or when every client runs on the same Docker network.
- The TLS ports (18091-18096 and 11207) are not published. Add them to the
  override in the same form when clients connect over TLS.
- The `ulimits` are upstream's Docker values for open files, core size and
  locked memory; they matter under load.
- Lower the per-service memory quotas during setup on a small host. The
  defaults the wizard proposes may not fit inside `COUCHBASE_MEM_LIMIT`.

# opencloud

[OpenCloud](https://opencloud.eu/), a file sync and share server with spaces,
WebDAV and web, desktop and mobile clients, in one container with no database.

## Run with Docker

```sh
cp .env.example .env   # then set OPENCLOUD_ADMIN_PASSWORD
docker compose up -d
```

Open `https://localhost:9200`, accept the self-signed certificate, and log
in as `admin` with `OPENCLOUD_ADMIN_PASSWORD`. If you change
`OPENCLOUD_PORT`, change the port in `OPENCLOUD_URL` to match.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `opencloud` a domain on port 9200. Set
`OPENCLOUD_URL` to `https://` plus that domain, and both `OPENCLOUD_PROXY_TLS`
and `OPENCLOUD_INSECURE` to `false`: the proxy terminates TLS with a real
certificate and forwards plain HTTP.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add an HTTPS domain for `opencloud` on
port 9200. Set `OPENCLOUD_URL`, `OPENCLOUD_PROXY_TLS` and
`OPENCLOUD_INSECURE` as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `OPENCLOUD_ADMIN_PASSWORD` | required | Password of the `admin` account, read on first start only. |
| `OPENCLOUD_URL` | `https://localhost:9200` | Exact `https://` URL the browser uses, port included. |
| `OPENCLOUD_PROXY_TLS` | `true` | `true` serves HTTPS with a self-signed certificate; `false` serves plain HTTP behind a TLS proxy. |
| `OPENCLOUD_INSECURE` | `true` | `true` skips certificate checks on internal calls to `OPENCLOUD_URL`; needed only with the self-signed certificate. |
| `OPENCLOUD_LOG_LEVEL` | `info` | Optional. Log level. |
| `OPENCLOUD_DEFAULT_LANGUAGE` | `en` | Optional. Default language of the web UI and emails, as an ISO 639-1 code. |
| `OPENCLOUD_BASIC_AUTH` | `false` | Optional. `true` allows basic auth for WebDAV clients without OpenID Connect. |
| `OPENCLOUD_MEM_LIMIT` | `2g` | Memory cap of `opencloud`, swap included. |
| `OPENCLOUD_PORT` | `9200` | Host port for the web UI (Docker only). |

Any other OpenCloud setting can be added as its environment variable on
`opencloud`.

## Storage

| Volume | Holds |
| --- | --- |
| `opencloud-config` | `opencloud.yaml`, with the secrets generated on first start |
| `opencloud-data` | User files, spaces, the user directory and search index |

## Notes

- The built-in identity provider uses `OPENCLOUD_URL` as its issuer. It
  refuses to start on a plain `http://` URL, and logins fail when the URL
  differs from the one in the browser.
- `opencloud init || true; opencloud server` writes `opencloud.yaml` with
  random secrets on first start, as upstream's compose does; later starts skip
  it. Back up both volumes together: the data cannot be read without the
  secrets in the config.
- `opencloudeu/opencloud:9` is the stable release line on its major tag.
  Upstream's compose defaults to `opencloud-rolling`, which ships a new major
  every few months.
- Upstream's compose runs thumbnails in a second container on an internal
  network and mounts extra CSP and app files. This template keeps the
  built-in thumbnailer and defaults, so it runs as one container. Office
  editing needs a separate office server and is left out.

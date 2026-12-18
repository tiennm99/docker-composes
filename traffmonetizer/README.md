# traffmonetizer

[Traffmonetizer](https://traffmonetizer.io), a client that shares unused
bandwidth for pay.

## Run with Docker

```sh
cp .env.example .env   # then set TRAFFMONETIZER_TOKEN
docker compose up -d
```

The device shows up in the Traffmonetizer dashboard within a minute. On an ARM
host, set `TRAFFMONETIZER_IMAGE_TAG` first.

## Coolify

Create a Docker Compose resource from this directory and set the variables
from `.env.example`. The client has no web UI, so it needs no domain.

## Dokploy

Create a Compose service with this directory's `compose.yaml` and set the
variables from `.env.example`. No domain is needed.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `TRAFFMONETIZER_IMAGE_TAG` | `latest` | Image for the host CPU: `latest` (x86_64 only), `arm64v8` or `arm32v7`. |
| `TRAFFMONETIZER_TOKEN` | required | Token from the Traffmonetizer dashboard. |
| `TRAFFMONETIZER_MEM_LIMIT` | `256m` | Memory cap, swap included. |

## Storage

| Volume | Holds |
| --- | --- |
| `traffmonetizer-data` | Device identity, so updates keep the same device in the dashboard |

## Notes

- Upstream publishes one tag per CPU and no multi-arch tag, so the tag is a
  variable. `latest` fails to start on ARM with an exec format error.
- To name the device in the dashboard, append `"--device-name", "<name>"` to
  `command:` before `"start"`.
- The token stays on the command line, as upstream runs it; anyone who can run
  `docker inspect` on the host can read it.

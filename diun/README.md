# diun

[Diun](https://crazymax.dev/diun/) watches the images of the host's
containers and notifies you when one has an update. It never pulls or
restarts anything.

## Run with Docker

```sh
cp .env.example .env
docker compose up -d
docker compose logs -f diun
```

Without a notifier, Diun only logs what it finds. To get messages, uncomment
a notifier's variables in `compose.yaml` (Telegram is shown) and set them.

## Coolify

Create a Docker Compose resource from this directory and set the variables
from `.env.example`. Give it no domain: Diun has no web UI. It watches every
container on the server it runs on, Coolify's own included.

## Dokploy

Create a Compose service with this directory's `compose.yaml` and set the
variables from `.env.example`. Add no domain, as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `DIUN_PROVIDERS_DOCKER_WATCHBYDEFAULT` | `true` | Watch every container; `false` watches only those labelled `diun.enable=true`. |
| `DIUN_WATCH_SCHEDULE` | `0 */6 * * *` | Cron for the watch cycle, in `TZ`. |
| `TZ` | `UTC` | Timezone for the schedule and log timestamps. |
| `DIUN_NOTIF_TELEGRAM_TOKEN` | unset | Optional. Telegram bot token. |
| `DIUN_NOTIF_TELEGRAM_CHATIDS` | unset | Optional. Comma-separated chat ids to notify. |
| `DIUN_WATCH_WORKERS` | `10` | Optional. Parallel registry lookups. |
| `DIUN_WATCH_JITTER` | `30s` | Optional. Random delay before each job. |
| `LOG_LEVEL` | `info` | Optional. Log level. |
| `DIUN_MEM_LIMIT` | `256m` | Memory cap of `diun`, swap included. |
| `DIUN_DOCKERPROXY_MEM_LIMIT` | `128m` | Memory cap of `dockerproxy`, swap included. |

Other notifiers (Discord, Slack, email, ntfy, Gotify, webhooks and more) use
`DIUN_NOTIF_<NAME>_<KEY>` variables; add them the same way.

## Storage

| Volume | Holds |
| --- | --- |
| `diun-data` | Diun's database of images it has seen |

Diun notifies on first sight of an image, so a fresh volume sends one round
of notifications for everything running.

## Notes

- Diun reaches the Docker API through `dockerproxy`
  (`tecnativa/docker-socket-proxy`), the only container that mounts the
  socket. Mounting the socket into Diun would give it root on the host: the
  API has no read-only mode, and `:ro` on a socket mount does not limit API
  calls. The proxy refuses every `POST`, so container create, `exec`, start
  and kill fail, and it grants only `CONTAINERS` (list containers) and
  `IMAGES` (inspect each container's image), all a watch cycle needs.
- `tecnativa/docker-socket-proxy` publishes no moving major tag, so it
  follows `latest`.

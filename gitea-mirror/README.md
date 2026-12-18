# gitea-mirror

[Gitea Mirror](https://github.com/RayLabsHQ/gitea-mirror), which mirrors a
GitHub account's repositories into a Gitea instance and keeps them in sync.

## Run with Docker

You need a running Gitea instance and a token for it, and a GitHub token.

```sh
cp .env.example .env   # then set the GitHub and Gitea variables
docker compose up -d
```

Open `http://localhost:4321`, create the first account, and the GitHub and
Gitea settings are already filled in from the environment. That account can
use both tokens, so create it right after the first start, before the port
or a domain is reachable from outside.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `gitea-mirror` a domain on port 4321. Set
`GITEA_MIRROR_URL` to that domain, without a trailing slash.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `gitea-mirror` on port
4321. Set `GITEA_MIRROR_URL` to it.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `GITHUB_USERNAME` | required | GitHub account to mirror from. |
| `GITHUB_TOKEN` | required | GitHub token with the `repo` and `read:org` scopes. |
| `GITEA_URL` | required | Gitea instance as this container reaches it, such as `https://gitea.example.com`. |
| `GITEA_USERNAME` | required | Gitea account that owns the mirrors. |
| `GITEA_TOKEN` | required | Token of that Gitea account. |
| `GITEA_MIRROR_URL` | `http://localhost:4321` | URL you open the UI on; sign-in is accepted only from it. |
| `GITEA_MIRROR_HTTP_IDLE_TIMEOUT` | `3600` | Seconds an outgoing request may wait for Gitea; at most `14340`. |
| `INCLUDE_PRIVATE` | `true` | Optional. Import private repositories. |
| `INCLUDE_PUBLIC` | `true` | Optional. Import public repositories. |
| `MIRROR_STARRED` | `false` | Optional. Also mirror starred repositories. |
| `GITEA_ORG_VISIBILITY` | `public` | Optional. Visibility of organizations it creates: `public`, `private`, `limited` or `default`. |
| `SCHEDULE_ENABLED` | `false` | Optional. Sync on a schedule; setting `SCHEDULE_INTERVAL` also turns it on. |
| `SCHEDULE_INTERVAL` | `0 22 * * *` | Optional. Cron expression or duration (`8h`); at most hourly. |
| `SCHEDULE_TIMEZONE` | `UTC` | Optional. Time zone of the cron expression. |
| `AUTO_MIRROR_REPOS` | `false` | Optional. Mirror newly imported repositories without a manual "Mirror All". |
| `GITEA_MIRROR_MEM_LIMIT` | `1g` | Memory cap, swap included. |
| `GITEA_MIRROR_PORT` | `4321` | Host port for the web UI (Docker only). |

Upstream documents many more settings; any of them can be added to
`environment:`.

## Storage

| Volume | Holds |
| --- | --- |
| `gitea-mirror-data` | Job database, settings, and the generated session and encryption secrets |

## Notes

- On first start the image generates its session and encryption secrets into
  `gitea-mirror-data`, so they move with the data they encrypt. Keep the volume
  when you upgrade.
- Whenever the connection variables are set, every setting variable that is
  set overwrites the stored setting on each start. The optional settings stay
  commented out, so changes made in the UI last; uncomment one to pin it.
- Gitea's migrate call sends nothing until the clone finishes, and Bun drops an
  idle request after 5 minutes. `GITEA_MIRROR_HTTP_IDLE_TIMEOUT` keeps the
  request open for large repositories; set it to at least Gitea's own clone
  timeout.
- `GITEA_URL` can point at Gitea on another host or, on the same Docker host,
  at Gitea's address on a network both containers share.

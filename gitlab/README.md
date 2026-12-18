# gitlab

[GitLab](https://about.gitlab.com/) Community Edition from the official
all-in-one image, which runs PostgreSQL, Redis, Sidekiq and nginx in one
container.

## Run with Docker

```sh
cp .env.example .env
docker compose up -d
```

The first start takes several minutes. Then read the generated root password
and sign in at `http://localhost:8080` as `root`:

```sh
docker compose exec gitlab grep 'Password:' /etc/gitlab/initial_root_password
```

The file is deleted on the first restart after 24 hours, so change the password
right away. Clone over SSH on port `2222`.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `gitlab` a domain on port 80. Set
`GITLAB_EXTERNAL_URL` to that domain, with `https://`. The proxy carries HTTP
only: for SSH clones, publish port 22 of `gitlab` on `GITLAB_SSH_PORT`
yourself, or clone over HTTPS.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `gitlab` on port 80. Set
`GITLAB_EXTERNAL_URL` to it. SSH needs a published port, as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `GITLAB_EXTERNAL_URL` | `http://localhost:8080` | Public URL; clone URLs and redirects use it. Must not contain a single quote. |
| `GITLAB_SSH_PORT` | `2222` | Host port for SSH, and the port shown in SSH clone URLs. |
| `TZ` | `UTC` | Time zone of the container and of GitLab. |
| `GITLAB_SMTP_ADDRESS` | empty | Optional. SMTP server; a non-empty value turns mail on. |
| `GITLAB_SMTP_PORT` | `587` | Optional. `587` uses STARTTLS, `465` implicit TLS. |
| `GITLAB_SMTP_USER_NAME` | empty | Optional. SMTP login. |
| `GITLAB_SMTP_PASSWORD` | empty | Optional. SMTP password; any character is safe. |
| `GITLAB_EMAIL_FROM` | `gitlab@example.com` | Optional. Sender address of GitLab's mail. |
| `GITLAB_MEM_LIMIT` | `12g` | Memory cap, swap included. |
| `GITLAB_HTTP_PORT` | `8080` | Host port for the web UI (Docker only). |

Any other `gitlab.rb` setting can be added as a line of
`GITLAB_OMNIBUS_CONFIG`.

## Storage

| Volume | Holds |
| --- | --- |
| `gitlab-config` | `/etc/gitlab`: `gitlab.rb`, generated secrets and SSH host keys |
| `gitlab-logs` | `/var/log/gitlab` |
| `gitlab-data` | Repositories, uploads, and the bundled PostgreSQL and Redis data |

## Notes

- **Memory.** GitLab needs at least 4 GB of RAM, and an idle instance uses 5
  to 6 GB on a many-core host, since Puma starts a worker per CPU core. The
  `12g` cap leaves room for that; below 4 GB it is killed during start-up. `shm_size: 256m` is needed because the default 64 MB
  is too small for GitLab's metrics files.
- **TLS ends at the proxy.** With an `https://` external URL, GitLab would
  serve 443 and request its own Let's Encrypt certificate, so nginx stays on
  plain port 80 and Let's Encrypt is off. On a plain Docker host with an
  `https://` URL, put your own proxy in front.
- **Health check.** The image's own health check can pass before nginx
  answers on the first start; wait for the sign-in page.
- **Mail.** The SMTP values are read through `ENV` in Ruby, so quotes in them
  cannot break the config. Without SMTP, GitLab sends no mail.
- **`latest` tag.** Upstream publishes no major tag. GitLab must not skip a
  required upgrade stop (at x.2, x.5, x.8 and x.11), and `latest` does not
  step through them: before pulling a newer `latest` across a stop, run that
  stop's exact tag first and let its background migrations finish. Back up
  with `gitlab-backup create` and keep a copy of
  `/etc/gitlab/gitlab-secrets.json`, which the backup leaves out.

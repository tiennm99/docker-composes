# ttyd

[ttyd](https://github.com/tsl0922/ttyd) serving [tmux](https://github.com/tmux/tmux)
in the browser, as a terminal workspace whose sessions keep running after the
tab closes.

## Run with Docker

```sh
cp .env.example .env   # then set TTYD_PASSWORD
docker compose up -d --build
```

Open `http://localhost:7681` and log in as `TTYD_USERNAME` with
`TTYD_PASSWORD`. Each URL has its own tmux session:

- `/` attaches to the session `main`.
- `/?arg=<name>` attaches to session `<name>`, creating it if needed.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `ttyd` a domain on port 7681.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `ttyd` on port 7681.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `TTYD_DEV_PACKAGES` | `build-essential python3 unzip zip xz-utils wget jq openssh-client` | Developer tools baked into the image, space-separated. `none` installs nothing. |
| `TTYD_PASSWORD` | required | Web login password. Generate one with `openssl rand -base64 24`. |
| `TTYD_USERNAME` | `ubuntu` | Web login user name. |
| `TZ` | `UTC` | Time zone of the shells, such as `Europe/Berlin`. |
| `TTYD_MEM_LIMIT` | `2g` | Memory cap of `ttyd`, swap included. |
| `TTYD_PORT` | `7681` | Host port for the web terminal (Docker only). |

## Storage

| Volume | Holds |
| --- | --- |
| `ttyd-home` | `/home/ubuntu`: shell config, logins, tools you install into `~/.local/bin` |
| `ttyd-workspace` | `/workspace`, where sessions start |

## Notes

- The image is `ubuntu:26.04` with ttyd and tmux from Ubuntu's archive, plus
  bash, git, curl and the SSH client. Shells run as the image's `ubuntu` user
  (uid 1000) without `sudo`. Put other tools in `~/.local/bin`, which is on
  `PATH` and survives a rebuild. Something every user needs belongs in the
  `Dockerfile`.
- ttyd and tmux update with the image: rebuild it to pick up Ubuntu's fixes.
- Login is HTTP basic auth, which the browser remembers until it closes. ttyd
  has no rate limiting, so keep the password long and random, and serve it
  over HTTPS. The entrypoint unsets the password before ttyd starts, so the
  shells do not inherit it. It still sits in ttyd's command line, which
  exposes nothing new: anyone logged in is already that user.
- `--check-origin` refuses WebSocket connections opened from another site's
  page.
- tmux sessions end when the container restarts. Create `~/.tmux.conf` for
  your own settings, such as `set -g mouse on`.
- **Developer tools.** The image bundles `build-essential`, `python3`,
  `unzip`, `zip`, `xz-utils`, `wget`, `jq`, `openssh-client`, so installs that
  compile native code or unpack archives work out of the box. If you do not
  need them, set `TTYD_DEV_PACKAGES` to `none` (or to only the packages you
  want) and rebuild for a smaller image.

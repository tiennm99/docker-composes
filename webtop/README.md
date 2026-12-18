# webtop

[Webtop](https://docs.linuxserver.io/images/docker-webtop/), a full Linux
desktop in the browser from LinuxServer, streamed by Selkies.

## Run with Docker

```sh
cp .env.example .env   # then set WEBTOP_PASSWORD
docker compose up -d
```

Open `https://localhost:3001`, accept the self-signed certificate, and log in
as `abc` with `WEBTOP_PASSWORD`. Keep your code in `/workspace`.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `webtop` a domain on port 3000. The proxy adds HTTPS
in front of the plain HTTP port.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add an HTTPS domain for `webtop` on port
3000.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `WEBTOP_PASSWORD` | required | Password of the web login. |
| `WEBTOP_USER` | `abc` | User name of the web login. |
| `WEBTOP_PUID` | `1000` | User id that owns the files in both volumes. |
| `WEBTOP_PGID` | `1000` | Group id that owns the files in both volumes. |
| `WEBTOP_TZ` | `UTC` | Desktop timezone. |
| `WEBTOP_TITLE` | `Webtop` | Optional. Browser tab title. |
| `WEBTOP_LC_ALL` | `en_US.UTF-8` | Optional. Session language, such as `de_DE.UTF-8`. |
| `WEBTOP_MEM_LIMIT` | `4g` | Memory cap of `webtop`, swap included. |
| `WEBTOP_HTTP_PORT` | `3000` | Host port for plain HTTP, for a proxy or `localhost` (Docker only). |
| `WEBTOP_HTTPS_PORT` | `3001` | Host port for HTTPS with a self-signed certificate (Docker only). |

## Storage

| Volume | Holds |
| --- | --- |
| `webtop-home` | `/config`, the home folder: desktop settings, browser profiles, logins and `proot-apps` installs |
| `webtop-workspace` | `/workspace`, for code |

## Notes

- The login is HTTP basic auth, the image's built-in option. Without
  `PASSWORD` the image serves the desktop, with a terminal and passwordless
  `sudo`, to anyone who reaches it, so the template requires one. For a
  public domain, consider stronger authentication in the proxy as well.
- Browsers need a secure context for the stream's video and audio. Use port
  3001 or a proxy with HTTPS; plain HTTP works only on `localhost`.
- An inline script at `/custom-cont-init.d/workspace`, the image's init hook,
  gives `/workspace` to the desktop user at each start.
- Software installed with `apt` is lost when the container is recreated.
  Install apps with `proot-apps install <app>` or into the home folder so
  they persist.
- `shm_size: 1gb` is upstream's value for every desktop image; browsers run
  out of shared memory at Docker's 64 MB default. No seccomp change is
  needed.
- `latest` is upstream's default, Ubuntu with Selkies' own desktop. Other
  desktops are flavour tags such as `ubuntu-xfce`, `ubuntu-kde` or
  `debian-mate`.

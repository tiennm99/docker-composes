# selkies

The [Selkies](https://github.com/selkies-project/selkies) reference desktop,
a minimal Ubuntu desktop with Firefox and Google Chrome streamed to the
browser.

## Run with Docker

```sh
cp .env.example .env   # then set SELKIES_PASSWORD
docker compose up -d --build
```

Open `https://localhost:8080`, accept the self-signed certificate, and log in
as `ubuntu` with `SELKIES_PASSWORD`. Keep your code in `/workspace`.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `selkies` a domain on port 8080. Set
`SELKIES_HTTPS` to `false`: the proxy terminates TLS and forwards plain HTTP.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add an HTTPS domain for `selkies` on port
8080. Set `SELKIES_HTTPS` to `false`, as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `SELKIES_DEV_PACKAGES` | `build-essential python3 unzip zip xz-utils wget jq openssh-client` | Developer tools baked into the image, space-separated. `none` installs nothing. |
| `SELKIES_PASSWORD` | required | Web login for user `ubuntu`, and that account's password inside the desktop. |
| `SELKIES_HTTPS` | `true` | `true` serves HTTPS with a self-signed certificate; `false` serves plain HTTP behind a TLS proxy. |
| `SELKIES_TZ` | `UTC` | Desktop timezone. |
| `SELKIES_WAYLAND` | `false` | Optional. `true` runs the desktop on the headless Wayland backend. |
| `SELKIES_MEM_LIMIT` | `4g` | Memory cap of `selkies`, swap included. |
| `SELKIES_PORT` | `8080` | Host port for the desktop (Docker only). |

## Storage

| Volume | Holds |
| --- | --- |
| `selkies-home` | `/home/ubuntu`: desktop settings, browser profiles, logins, and apps installed from the Apps panel or with `proot-apps` |
| `selkies-workspace` | `/workspace`, for code |

## Notes

- The image ships no `/workspace`, and nothing at startup changes the owner
  of a mounted volume, so a fresh volume there would belong to root. The
  `Dockerfile` creates the folder owned by `ubuntu`, and Docker copies that
  owner into the new volume.
- `PASSWD` is required because the image's own default, `mypasswd`, is
  public.
- `shm_size: 2gb` is upstream's value; the browsers crash at Docker's 64 MB
  default.
- Browsers need a secure context for the stream's video and audio. Plain
  Docker therefore keeps the image's self-signed HTTPS; behind a platform
  proxy the proxy provides it.
- Software installed with `apt` or `sudo` lives in the container and is lost
  when it is recreated. Apps from the Apps panel or `proot-apps` live in the
  home volume and persist. The Apps panel needs `ptrace`, which Docker's
  default seccomp profile allows; no seccomp change is needed.
- No GPU is passed in, so encoding runs on the CPU.
- `latest-ubuntu26.04` is upstream's moving tag for the newest release on
  Ubuntu 26.04; upstream publishes no tag without a distribution suffix.
- **Developer tools.** The image bundles `build-essential`, `python3`,
  `unzip`, `zip`, `xz-utils`, `wget`, `jq`, `openssh-client`, so installs that
  compile native code or unpack archives work out of the box. If you do not
  need them, set `SELKIES_DEV_PACKAGES` to `none` (or to only the packages you
  want) and rebuild for a smaller image.

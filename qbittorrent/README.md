# qbittorrent

[qBittorrent](https://www.qbittorrent.org), a BitTorrent client with a web
UI, from the LinuxServer image, with the
[VueTorrent](https://github.com/VueTorrent/VueTorrent) web UI added.

## Run with Docker

```sh
cp .env.example .env   # then set QBITTORRENT_WEBUI_PASSWORD
docker compose up -d
```

Open `http://localhost:8080` and sign in with `QBITTORRENT_WEBUI_USERNAME`
(`admin` by default) and your password. To switch to VueTorrent, go to
**Settings > WebUI**, turn on **Use alternative WebUI** and set its path to
`/vuetorrent`.

Open the peer port (`6881` by default), TCP and UDP, in the host's firewall
so other peers can reach you.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `qbittorrent` a domain on port 8080. Under
**Settings > WebUI**, turn on **Enable reverse proxy support**. The proxy
carries the web UI only: publish the peer port yourself, TCP and UDP, with the
same number on both sides.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `qbittorrent` on port 8080.
Turn on reverse proxy support and publish the peer port, as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `QBITTORRENT_WEBUI_USERNAME` | `admin` | Web UI login, set on every start. |
| `QBITTORRENT_WEBUI_PASSWORD` | required | Web UI password, set on every start. Avoid `$` in it. |
| `QBITTORRENT_PUID`, `QBITTORRENT_PGID` | `1000` | User and group that own the files in the volumes. |
| `QBITTORRENT_WEBUI_PORT` | `8080` | Web UI port, the same inside the container and on the host. |
| `QBITTORRENT_TORRENTING_PORT` | `6881` | Peer port, TCP and UDP, the same inside and on the host. |
| `TZ` | `UTC` | Time zone. |
| `QBITTORRENT_MEM_LIMIT` | `2g` | Memory cap, swap included. |

## Storage

| Volume | Holds |
| --- | --- |
| `qbittorrent-config` | Settings, the torrent list and resume data |
| `qbittorrent-downloads` | `/downloads`, the default save path |

## Notes

- **Login from the environment.** qBittorrent has no setting for it, so a
  start-up script, written inline in `compose.yaml` and run from the image's
  `/custom-cont-init.d`, hashes the password the way qBittorrent stores it
  (PBKDF2-SHA512) and writes the login into `qBittorrent.conf` before
  qBittorrent starts. A login changed in the UI is replaced on the next start.
  The script needs qBittorrent 5.3.0 or later, which keeps the login in the
  `[WebUI]` section; an older pinned image would ignore it.
- **Same port inside and out.** The web UI refuses requests when the published
  port differs from `WEBUI_PORT`, and the client announces its own peer port
  to other peers, so both ports keep one number on both sides.
- **VueTorrent** is installed by its LinuxServer mod on every start, which
  also keeps it up to date. It is served by qBittorrent itself, behind the
  same login.
- **Reverse proxy support.** Without it, qBittorrent sees every visitor as the
  proxy's address, so failed logins by anyone would ban everyone.
- **Disk.** qBittorrent has no total-size limit; watch the host's free space
  and set seeding limits in its settings.

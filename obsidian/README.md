# obsidian

[Obsidian](https://obsidian.md/) desktop in the browser, from the
LinuxServer image, so plugins such as Obsidian Git or Self-hosted LiveSync
keep running on the server.

## Run with Docker

```sh
cp .env.example .env   # then set OBSIDIAN_PASSWORD
docker compose up -d
```

Open `https://localhost:3001`, accept the self-signed certificate, and log in
as `abc` with `OBSIDIAN_PASSWORD`. Open or create a vault under
`/workspace`, for example `/workspace/notes`.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `obsidian` a domain on port 3000. The proxy adds
HTTPS in front of the plain HTTP port.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add an HTTPS domain for `obsidian` on port
3000.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `OBSIDIAN_PASSWORD` | required | Password of the web login. |
| `OBSIDIAN_USER` | `abc` | User name of the web login. |
| `OBSIDIAN_PUID` | `1000` | User id that owns the files in both volumes. |
| `OBSIDIAN_PGID` | `1000` | Group id that owns the files in both volumes. |
| `OBSIDIAN_TZ` | `UTC` | Timezone, also used for commit times. |
| `OBSIDIAN_TITLE` | `Obsidian` | Optional. Browser tab title. |
| `OBSIDIAN_LC_ALL` | `en_US.UTF-8` | Optional. Session language, such as `de_DE.UTF-8`. |
| `OBSIDIAN_MEM_LIMIT` | `2g` | Memory cap of `obsidian`, swap included. |
| `OBSIDIAN_HTTP_PORT` | `3000` | Host port for plain HTTP, for a proxy or `localhost` (Docker only). |
| `OBSIDIAN_HTTPS_PORT` | `3001` | Host port for HTTPS with a self-signed certificate (Docker only). |

## Storage

| Volume | Holds |
| --- | --- |
| `obsidian-home` | `/config`, the home folder: Obsidian settings and plugins, and git logins |
| `obsidian-workspace` | `/workspace`, for vaults |

## Notes

- The login is HTTP basic auth, the image's built-in option. Without
  `PASSWORD` the image serves Obsidian, with a terminal and passwordless
  `sudo`, to anyone who reaches it, so the template requires one. For a
  public domain, consider stronger authentication in the proxy as well.
- Browsers need a secure context for the stream's video and audio. Use port
  3001 or a proxy with HTTPS; plain HTTP works only on `localhost`.
- An inline script at `/custom-cont-init.d/workspace`, the image's init hook,
  gives `/workspace` to the desktop user at each start.
- The image includes `git`. Keep git credentials or SSH keys under `/config`
  so they survive a recreate.
- `shm_size: 1gb` is upstream's value; Electron apps run out of shared memory
  at Docker's 64 MB default. No seccomp change is needed.
- `latest` is LinuxServer's only moving tag for this image.

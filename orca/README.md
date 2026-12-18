# orca

[Orca](https://github.com/stablyai/orca) run headless with `orca serve`, as a
Remote Orca Server that a browser, the Orca desktop app or the Orca mobile app
connects to.

## Run with Docker

```sh
cp .env.example .env
docker compose up -d
```

The first start downloads the Orca AppImage (about 250 MB) and unpacks it, so
it takes a minute or more. Then create a pairing link:

```sh
docker compose exec orca orca pair --address ws://localhost:6768
```

Open the printed browser link, or paste the `orca://pair` link into the
desktop app under **Settings → Remote Orca Servers → Add Server**. For Orca
Mobile, add `--mobile` and scan the QR code. The address is what the client
dials: use the host port you published, and the host's LAN address in place
of `localhost` for a client on another machine.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `orca` an HTTPS domain on port 6768. Set
`ORCA_PAIRING_ADDRESS` to `wss://` plus that domain. Pair from the container's
terminal with `orca pair --address wss://<domain>`.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add an HTTPS domain for `orca` on port
6768. Set `ORCA_PAIRING_ADDRESS` and pair as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `ORCA_DEV_PACKAGES` | `build-essential python3 unzip zip xz-utils wget jq openssh-client` | Developer tools baked into the image, space-separated. `none` installs nothing. |
| `ORCA_PAIRING_ADDRESS` | empty | Address clients dial, as `wss://<domain>` behind a proxy. Empty advertises the container's own address. |
| `TZ` | `UTC` | Timezone for the shell, logs and commit times. |
| `ORCA_MEM_LIMIT` | `8g` | Memory cap of `orca`, swap included; agents, terminals and builds run inside it. |
| `ORCA_HTTP_PORT` | `6768` | Host port for the server (Docker only). |

## Storage

| Volume | Holds |
| --- | --- |
| `orca-home` | `/home/ubuntu`: the Orca AppImage and its cache, Orca's state and paired devices, agent CLIs and their logins, tools you install |
| `orca-workspace` | `/workspace`: the repositories the agents work on |

## Notes

- Upstream ships no image, so the `Dockerfile` builds one from `ubuntu:26.04`
  with a shell, git, and the Electron libraries, virtual display and
  fonts upstream's headless Docker test installs. `entrypoint.sh` installs the
  AppImage into home.
- Each start asks GitHub for the latest release and downloads it when the tag
  differs from `~/.local/bin/orca-ide.version`, so a restart updates Orca. The
  download is checked against the SHA-256 digest GitHub records, and a
  mismatch stops the start. When GitHub cannot be reached, the installed
  version starts with a warning. Delete `~/.local/bin/orca-ide` to force a new
  download.
- `APPIMAGE_EXTRACT_AND_RUN=1` runs the AppImage without FUSE, which a
  container lacks. Orca starts its own virtual display and turns off the
  Electron sandbox when user namespaces are missing; the dbus error at start is
  harmless.
- The server starts with `--no-pairing`, so no link reaches the logs; links
  come only from `orca pair` in a shell. `orca pair devices` lists
  paired devices and `orca pair revoke <id>` removes one.
- Orca accepts connections from localhost and private-network addresses
  only. A proxy on the same host connects from a Docker address, which counts
  as private; `--allow-public` (added to `args` in `entrypoint.sh`)
  would accept the rest.
- Upstream advises against exposing the port to the internet. On a public
  domain the pairing token is the only barrier, and pairing gives a shell
  inside the container. The container user has no `sudo`. Treat every link as a password, or
  keep the port on a private network or VPN.
- `hostname:` is fixed so the machine name paired clients show stays the same across
  recreates, rather than a new container ID each time.
- `shm_size: 256m` is upstream's own value; Docker's 64 MB default is too small
  for the Chromium behind Orca's browser panes. `init: true` reaps processes
  terminals and agents leave behind.
- Only Latin and emoji fonts are installed. For CJK pages in browser panes,
  add `fonts-noto-cjk` to the `Dockerfile`.
- **Developer tools.** The image bundles `build-essential`, `python3`,
  `unzip`, `zip`, `xz-utils`, `wget`, `jq`, `openssh-client`, so installs that
  compile native code or unpack archives work out of the box. If you do not
  need them, set `ORCA_DEV_PACKAGES` to `none` (or to only the packages you
  want) and rebuild for a smaller image.

## Installing tools

Only `/home/ubuntu` and `/workspace` survive a rebuild, so install tools into
home from a terminal inside Orca; `~/.local/bin` is already on `PATH`.
Installers that target home work as they are, for example:

```sh
curl -fsSL https://claude.ai/install.sh | bash      # Claude Code
curl -LsSf https://astral.sh/uv/install.sh | sh      # Python via uv
```

Some installers need system packages the image leaves out: fnm (Node.js)
needs `unzip`, and Rust needs a C linker from `build-essential`. Add them to
the `apt-get install` line in the `Dockerfile` and rebuild.

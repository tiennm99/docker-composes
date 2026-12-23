# pi-roam

[Pi Roam](https://pi.dev/roam), Earendil's shared workspace for coding agents
and the apps they build, run as a server you open in a browser. It is a public
alpha.

## Run with Docker

```sh
cp .env.example .env
docker compose up -d --build
```

The first start downloads Pi Roam (about 125 MB), so give it a minute. Then
print a sign-in link and open it:

```sh
docker compose exec pi-roam pi-roam
```

The link signs in the owner, works once and lasts 10 minutes; run the command
again for a new one. Then connect a model provider in the page and start a
session in a folder under `/workspace`.

Without `PI_ROAM_PUBLIC_HOST`, Pi Roam answers only on `localhost`, so open it
on the Docker host itself. From another machine, forward the port with
`ssh -L 8799:localhost:8799 <host>`, or put an HTTPS proxy in front as below.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `pi-roam` an HTTPS domain on port 8799. Set
`PI_ROAM_PUBLIC_HOST` to that domain, without `https://`. Run `pi-roam` in the
container's terminal for a sign-in link, and replace its
`http://127.0.0.1:8799` with `https://<domain>`.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add an HTTPS domain for `pi-roam` on port
8799. Set `PI_ROAM_PUBLIC_HOST` and sign in as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `PI_ROAM_DEV_PACKAGES` | `build-essential python3 unzip zip xz-utils wget jq openssh-client` | Developer tools baked into the image, space-separated. `none` installs nothing. |
| `PI_ROAM_PUBLIC_HOST` | empty | Host name the HTTPS proxy forwards, such as `roam.example.com`. Empty allows `localhost` only. |
| `PI_ROAM_PORT` | `8799` | Port Pi Roam listens on, and the host port (Docker). Behind a proxy, the domain's port must match it. |
| `TZ` | `UTC` | Timezone for the shell, logs and commit times. |
| `PI_ROAM_MEM_LIMIT` | `4g` | Memory cap of `pi-roam`, swap included; agents, terminals and builds run inside it. |

## Storage

| Volume | Holds |
| --- | --- |
| `pi-roam-home` | `/home/ubuntu`: Pi Roam and its data, sign-ins, model logins and the key that encrypts them, plugins, tools you install |
| `pi-roam-workspace` | `/workspace`: the repositories the agents work on |

## Notes

- Agents run without a sandbox, as the container user: they can read everything
  in both volumes and use any login stored there. Roles in Pi Roam limit people
  and agents inside the app, not in a shell. The container user has no `sudo`.
- Anyone signed in as the owner has a shell in the container. Serve it over
  HTTPS only, and treat a sign-in link as a password. The entrypoint cuts the
  link's token from the log; `pi-roam` in the container prints a full one.
- Upstream ships no image, so the `Dockerfile` builds one from `ubuntu:26.04`.
  Each start runs upstream's installer, which installs or updates the latest
  stable build in home and checks every download against the SHA-256 in its
  manifest; a restart is therefore an update. When the installer fails, the
  installed build starts with a warning.
- Pi Roam listens on loopback and refuses a `localhost` request that arrives on
  any other address, as one through a published port does. `socat` forwards the
  container's own addresses to loopback. The host and container ports are the
  same because Pi Roam also checks the port in the `Host` header.
- `PI_ROAM_PUBLIC_HOST` is passed as `--public-host`. A build without that flag
  gets the same result from the small plugin in `public-host/`, which the
  entrypoint copies into home and removes once the flag exists.
- For invite links that open at the domain, also add it in the page under
  **Settings → This Pi → Public address**.
- The proxy must pass the browser's `Host` header and WebSocket upgrades, which
  Traefik and Caddy do as they are.
- The installer runs with `--no-enroll`, so the container is not connected to
  Radius, Earendil's optional paid service. Sign in to it from the page if you
  want its models or remote access.
- `hostname:` is fixed so the machine name stays the same across recreates.
  `init: true` reaps the processes terminals and agents leave behind.
- **Developer tools.** The image bundles `build-essential`, `python3`,
  `unzip`, `zip`, `xz-utils`, `wget`, `jq`, `openssh-client`, so installs that
  compile native code or unpack archives work out of the box. If you do not
  need them, set `PI_ROAM_DEV_PACKAGES` to `none` (or to only the packages you
  want) and rebuild for a smaller image.

## Installing tools

Only `/home/ubuntu` and `/workspace` survive a rebuild, so install tools into
home from a terminal in Pi Roam; `~/.local/bin` is already on `PATH`. Pi Roam
keeps its own Node.js private, so install one if your projects need it.
Installers that target home work as they are, for example:

```sh
curl -LsSf https://astral.sh/uv/install.sh | sh      # Python via uv
```

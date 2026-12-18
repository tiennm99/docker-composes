# code-server

[code-server](https://github.com/coder/code-server), VS Code in the browser,
built on Coder's official image with a persistent home and workspace.

## Run with Docker

```sh
cp .env.example .env   # then set CODE_SERVER_PASSWORD
docker compose up -d
```

Open `http://localhost:8080` and sign in with the password. The editor opens
`/workspace`.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `code-server` an HTTPS domain on port 8080.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add an HTTPS domain for `code-server` on
port 8080.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `CODE_SERVER_DEV_PACKAGES` | `build-essential python3 unzip zip xz-utils wget jq openssh-client` | Developer tools baked into the image, space-separated. `none` installs nothing. |
| `CODE_SERVER_PASSWORD` | required | Web UI password; `openssl rand -base64 24`. |
| `TZ` | `UTC` | Timezone for the shell, logs and commit times. |
| `CODE_SERVER_APP_NAME` | `code-server` | Optional. Name in the title bar and welcome page. |
| `CODE_SERVER_MEM_LIMIT` | `4g` | Memory cap of `code-server`, swap included; builds run inside it. |
| `CODE_SERVER_HTTP_PORT` | `8080` | Host port for the web UI (Docker only). |

## Storage

| Volume | Holds |
| --- | --- |
| `code-server-home` | `/home/coder`: settings, extensions, shell history, CLI logins, tools you install |
| `code-server-workspace` | `/workspace`: your code |

## Notes

- The `Dockerfile` only creates `/workspace` owned by `coder` and makes it the
  working directory, so a new volume there starts writable and the editor
  opens it. Everything else is the upstream image: Debian with `git`, `bash`,
  `zsh`, `curl` and `sudo`.
- Without a password, code-server would generate one into a file only readable
  from inside the container, so the compose file refuses to start without it.
- The `coder` user has passwordless `sudo`: anyone who can sign in is root in
  the container. Serve it over HTTPS only.
- `latest` moves with every release; upstream publishes no major tag.
- **Developer tools.** The image bundles `build-essential`, `python3`,
  `unzip`, `zip`, `xz-utils`, `wget`, `jq`, `openssh-client`, so installs that
  compile native code or unpack archives work out of the box. If you do not
  need them, set `CODE_SERVER_DEV_PACKAGES` to `none` (or to only the packages
  you want) and rebuild for a smaller image.

## Installing tools

Only `/home/coder` and `/workspace` survive a rebuild, so install tools into
home from the editor's terminal; `~/.local/bin` is already on `PATH`.
Installers that target home work as they are, for example:

```sh
curl -LsSf https://astral.sh/uv/install.sh | sh      # Python via uv
```

Some installers need system packages the image leaves out: fnm (Node.js)
needs `unzip`, and Rust needs a C linker from `build-essential`. Add an
`apt-get install` line to the `Dockerfile` so they survive a rebuild;
`sudo apt-get install` works only until the next one.

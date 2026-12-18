# netdata

[Netdata](https://www.netdata.cloud/), a real-time monitoring agent for the
host it runs on and its containers.

> [!WARNING]
> The dashboard has no login, and it shows the host's processes, logs and
> files to anyone who can reach it. The override publishes it on every
> interface, so on a host reachable from outside, bind it to `127.0.0.1`,
> keep it behind a firewall, or put an access policy in front of its domain.

## Run with Docker

```sh
cp .env.example .env
docker compose up -d
```

Open `http://localhost:19999`. To keep it local, change the port to
`127.0.0.1:19999:19999` in `compose.override.yaml`. To connect the agent to Netdata Cloud,
uncomment the `NETDATA_CLAIM_*` lines in `compose.yaml` and set them;
without them it runs standalone.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `netdata` a domain on port 19999. The dashboard has
no login of its own, so protect the domain (an access policy in front of it),
or claim the agent to Netdata Cloud and use the dashboard there.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `netdata` on port 19999.
Protect it as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `NETDATA_HOSTNAME` | `netdata` | Node name on the dashboard and in Netdata Cloud; set it to the host's name. |
| `NETDATA_CLAIM_TOKEN` | unset | Optional. Netdata Cloud claim token from the Cloud's "Connect Nodes" page. |
| `NETDATA_CLAIM_ROOMS` | unset | Optional. Comma-separated Cloud room IDs to join. |
| `NETDATA_CLAIM_URL` | `https://app.netdata.cloud` | Optional. Cloud URL. |
| `NETDATA_MEM_LIMIT` | `1g` | Memory cap of `netdata`, swap included. |
| `NETDATA_DOCKERPROXY_MEM_LIMIT` | `128m` | Memory cap of `dockerproxy`. |
| `NETDATA_PORT` | `19999` | Host port for the dashboard (Docker only). |

## Storage

| Volume | Holds |
| --- | --- |
| `netdata-config` | Agent configuration |
| `netdata-lib` | Metrics database and Cloud claim state |
| `netdata-cache` | Cache |

The agent also mounts host paths read-only (`/`, `/proc`, `/sys`,
`/var/log`, `/etc/passwd`, `/etc/group`, `/etc/os-release`, `/run/dbus`) to
read the host's metrics and logs.

## Notes

- `pid: host` lets the agent see every host process for per-application
  charts. `SYS_PTRACE` lets it read those processes' details, `SYS_ADMIN`
  lets it read cgroup and namespace data for containers, and
  `apparmor:unconfined` stops the host's default AppArmor profile from
  blocking those reads. All three come from upstream's Docker guide.
- Container names come through `dockerproxy`, which holds the Docker socket
  read-only and opens only the containers endpoint, so the agent itself
  never touches the socket.
- Upstream runs the agent with `network_mode: host`. This template uses the
  default network instead, so a platform proxy can route to it and the
  socket proxy is not exposed on the host. Without host networking the agent
  cannot chart the host's network interfaces and sockets, discover services
  listening on the host, or show the network viewer. Add
  `network_mode: host` to `netdata` if you need those, and then reach the
  dashboard on the host's port 19999 directly.
- The image runs its own health check. `v2` is upstream's major tag.

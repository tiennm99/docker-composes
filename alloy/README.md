# alloy

[Grafana Alloy](https://grafana.com/docs/alloy/latest/) shipping host and
container metrics and logs to Grafana Cloud, or to any Prometheus remote-write
and Loki push endpoint.

## Run with Docker

```sh
cp .env.example .env   # then set the endpoint and credential variables
docker compose up -d
```

Run it once per host. Check it with
`curl http://127.0.0.1:${ALLOY_HTTP_PORT:-12345}/-/ready`, and open that port
on the host for Alloy's component view.

For Grafana Cloud, the URLs and user ids are under your stack's **Details**,
on the Prometheus and Loki cards. Create one access policy token with the
`metrics:write` and `logs:write` scopes and use it as both passwords.

## Coolify

Create a Docker Compose resource from this directory and set the variables
from `.env.example`. It has no web UI to expose, so it needs no domain.

## Dokploy

Create a Compose service with this directory's `compose.yaml` and set the
variables from `.env.example`. No domain is needed.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `ALLOY_PROMETHEUS_URL` | required | Prometheus remote-write URL. |
| `ALLOY_PROMETHEUS_USERNAME` | required | Basic-auth user for it (the Grafana Cloud user id). |
| `ALLOY_PROMETHEUS_PASSWORD` | required | Basic-auth password for it (a Grafana Cloud token). |
| `ALLOY_LOKI_URL` | required | Loki push URL. |
| `ALLOY_LOKI_USERNAME` | required | Basic-auth user for it. |
| `ALLOY_LOKI_PASSWORD` | required | Basic-auth password for it. |
| `ALLOY_INSTANCE` | host name | Optional. Value of the `instance` label on everything sent. |
| `ALLOY_HTTP_PORT` | `12345` | Port of Alloy's UI and API, on the host's loopback. |
| `ALLOY_MEM_LIMIT` | `2g` | Memory cap of `alloy`, swap included. |
| `ALLOY_DOCKERPROXY_PORT` | `2375` | Port of the read-only Docker API, on the host's loopback. |
| `ALLOY_DOCKERPROXY_MEM_LIMIT` | `64m` | Memory cap of `dockerproxy`, swap included. |
| `ALLOY_CONTAINERDPROXY_MEM_LIMIT` | `128m` | Memory cap of `containerdproxy`, swap included. |

## Storage

| Volume or path | Holds |
| --- | --- |
| `alloy-data` | Write-ahead log and log read positions |
| `/proc`, `/sys`, `/`, `/dev/disk`, `/run/udev` | Host, read-only: host metrics |
| `/var/lib/docker` | Host, read-only: container metadata |
| `/var/log`, `/etc/machine-id` | Host, read-only: journal and log files |
| `/var/run/docker.sock` | Host, read-only, in `dockerproxy` only |
| `/run/containerd/containerd.sock` | Host, read-only, in `containerdproxy` only |
| `containerdproxy-socket` | The filtered containerd socket, written by `containerdproxy`, read-only in `alloy` |

## Notes

- **What it sends.** Host metrics (CPU, memory, load, disks, filesystems,
  network, pressure, temperatures, clock), container metrics (CPU, memory,
  disk and network bytes, health, OOM kills), every container's logs, the
  systemd journal, and `/var/log/{syslog,messages,*.log}`. Each metric family
  is cut to a keep list so the series count stays inside free tiers; add a
  name to the `regex` of a `prometheus.relabel` block to send more.
- **Host bind mounts.** This is a monitoring agent for the host it runs on,
  so it reads host paths, all read-only. `/` is mounted so the filesystem
  collector can measure every mount point, which also lets the container read
  any host file: treat it as sensitive.
- **Host networking.** `/proc/net` describes the network namespace of the
  process reading it, so without host networking the network metrics would
  describe the container. `alloy` and `dockerproxy` therefore share the host
  network and listen on `127.0.0.1` only; nothing is published.
- **Docker access.** Alloy reaches Docker only through `dockerproxy`, which
  allows read calls (`CONTAINERS`, `NETWORKS`, `IMAGES`, `INFO`, `VERSION`,
  `EVENTS`) and refuses every write, so a compromised Alloy cannot start a
  container. Container inspect still shows other containers' environment
  variables, and the proxy listens on the host's loopback, so every local user
  of the host can read them, not only members of the `docker` group. Run it
  only on hosts whose local users you trust. `LOG_LEVEL: warning` silences the proxy's per-request log, which
  Alloy's polling would otherwise fill.
- **containerd access.** On a host where `docker info` reports the storage
  driver `overlayfs` (the containerd image store, the default on fresh Docker
  29+ installs), cAdvisor also needs the containerd API to find each
  container; without it no per-container metrics are sent. The containerd
  socket has no access control of its own and grants full control of every
  container, so Alloy never mounts it. `containerdproxy` runs
  [Envoy](https://www.envoyproxy.io/) with the socket mounted and serves a
  filtered copy in the `containerdproxy-socket` volume. Its RBAC filter allows
  only the two read calls cAdvisor makes,
  `containerd.services.containers.v1.Containers/Get` and
  `containerd.services.version.v1.Version/Version`, and answers everything
  else with `403`. `Containers/Get` returns a container's spec, environment
  included, the same disclosure the Docker proxy already allows. It runs as
  root because the host socket is `root:root 0660`, with every capability
  dropped and no network. On `overlay2` hosts containerd is never called and
  the proxy sits idle. Per-container filesystem usage stays empty on
  containerd-store hosts.
- **Old log lines.** After a restart, Alloy re-reads each container's last
  logged second. Lines older than 7 days are dropped before sending, since
  Grafana Cloud Loki rejects them.
- **No health check.** The image has no `curl` or `wget`; use the
  `/-/ready` endpoint from the host.
- `grafana/alloy` and `tecnativa/docker-socket-proxy` publish no major tag,
  so both use `latest`. Envoy publishes no major tag either; its
  `distroless-v1.40-latest` tag follows patch releases of one minor line.

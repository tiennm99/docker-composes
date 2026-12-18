# wg-easy

[wg-easy](https://wg-easy.github.io/wg-easy/latest/), a WireGuard VPN server
with a web UI for adding clients and downloading their configs or QR codes.

## Run with Docker

```sh
cp .env.example .env   # set INSECURE=true to use the UI over plain HTTP
docker compose up -d
```

Open `http://localhost:51821`, create the admin account in the setup wizard,
and enter the host clients connect to: the server's public IP or a DNS name
that points straight at it. Allow UDP 51820 in the host firewall. The wizard
has no login until it is finished, and the UI port is published on every
interface, so finish it right after the first start or use the unattended
setup below.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `wg-easy` a domain on port 51821; keep `INSECURE`
`false`, since the proxy serves HTTPS. The proxy carries HTTP only, so add
`ports: ["51820:51820/udp"]` to `wg-easy` in the resource's compose file. The
wizard is open to anyone until it is finished; finish it right after the
first deploy, or use the unattended setup below.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `wg-easy` on port 51821.
Publish UDP 51820 yourself, as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `INSECURE` | `false` | `true` allows the UI and its login over plain HTTP. |
| `DISABLE_IPV6` | `true` | `false` hands clients IPv6 too; needs IPv6 on the host and the Compose network. |
| `INIT_ENABLED` | `true` | Optional. Turns on the unattended setup below. |
| `INIT_USERNAME` | `admin` | Optional. First admin user. |
| `INIT_PASSWORD` | required if uncommented | Optional. First admin password; it must be long. |
| `INIT_HOST` | `vpn.example.com` | Optional. Endpoint clients connect to; never a host behind an HTTP proxy. |
| `INIT_PORT` | `51820` | Optional. WireGuard port, for the server and in client configs. |
| `INIT_DNS` | `1.1.1.1,8.8.8.8` | Optional. DNS servers handed to clients. |
| `TRUSTED_PROXIES` | unset | Optional. Comma-separated proxy addresses allowed to forward client IPs. |
| `DISABLE_VERSION_CHECK` | `false` | Optional. Stops the update check. |
| `WG_EASY_MEM_LIMIT` | `256m` | Memory cap of `wg-easy`, swap included. |
| `WG_EASY_UI_PORT` | `51821` | Host port for the web UI (Docker only). |
| `WG_EASY_WG_PORT` | `51820` | Host UDP port for WireGuard (Docker only). |

The `INIT_*` variables run the first setup without the wizard and act only
on a new installation. Once it is done, comment them out again so the admin
password lives only in wg-easy's database. If `WG_EASY_WG_PORT` differs from
51820, keep the interface port at 51820 and set the client port in the admin
panel to the host port.

## Storage

| Volume | Holds |
| --- | --- |
| `wg-easy-data` | Database, server keys and every client; losing it means setting up every client again |

## Notes

- `NET_ADMIN` lets the container create the WireGuard interface and its
  firewall rules. `SYS_MODULE` with the read-only `/lib/modules` mount lets
  it load the host's `wireguard` module, which is why this service mounts a
  host path.
- If the logs show the interface or firewall rules failing because a module
  is missing, the container could not load it on that host. Load
  `wireguard`, `iptable_nat` and `iptable_filter` on the host with
  `modprobe`, and list them in `/etc/modules-load.d/` so they load at boot.
- IPv6 is off by default, unlike upstream: the default Compose network has no
  IPv6, so clients would get IPv6 addresses and routes that lead nowhere. To
  turn it on, enable IPv6 in Docker and on the project's network, set
  `DISABLE_IPV6=false`, and add the sysctls `net.ipv6.conf.all.disable_ipv6=0`,
  `net.ipv6.conf.all.forwarding=1` and `net.ipv6.conf.default.forwarding=1`.

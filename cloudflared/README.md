# cloudflared

[Cloudflare Tunnel](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/)
connector. It dials out to Cloudflare and serves whatever the tunnel routes,
so it needs no inbound port or public IP.

## Run with Docker

Create a tunnel in the Cloudflare dashboard (Zero Trust > Networks >
Tunnels), choose Docker, and copy the token from the shown command.

```sh
cp .env.example .env   # then set TUNNEL_TOKEN
docker compose up -d
```

Add public hostnames to the tunnel in the dashboard, pointing at the
services to expose.

## Coolify

Create a Docker Compose resource from this directory and set `TUNNEL_TOKEN`.
Give it no domain: hostnames belong to the tunnel, not to Coolify's proxy.

## Dokploy

Create a Compose service with this directory's `compose.yaml` and set
`TUNNEL_TOKEN`. Add no domain, as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `TUNNEL_TOKEN` | required | Connector token of a remotely managed tunnel; it grants control of that tunnel. |
| `CLOUDFLARED_MEM_LIMIT` | `256m` | Memory cap of `cloudflared`, swap included. |

## Storage

| Volume | Holds |
| --- | --- |
| none | The tunnel's routes live in Cloudflare; the container keeps no state. |

## Notes

- `host.docker.internal` resolves to the Docker host, so a tunnel route can
  reach a service on the host without host networking, such as
  `ssh://host.docker.internal:22` or `http://host.docker.internal:8080`.
  A service in another Compose project is reachable only through a port
  published on the host, or by joining cloudflared to that project's network.
- The metrics server listens on port 2000 inside the container, unpublished;
  the health check asks it whether the tunnel has a live connection.

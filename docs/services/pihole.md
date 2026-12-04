# Pi-hole

Not a service in Container Manager project arr-compose. It runs as its own Compose project at `/volume1/docker/pihole` (`docker-compose.yml`). Image `pihole/pihole:latest` (2026.11.0 was running on 4 December 2026).

Network-wide DNS filtering, plus an admin UI on the LAN.

## How it runs

| | |
| --- | --- |
| Image | `pihole/pihole:latest` |
| Hostname | `pihole` |
| Restart | `unless-stopped` |
| Network | Compose project network `pi-hole_default` |
| DNS ports | 53/tcp and 53/udp on the host |
| Admin UI | 8053 → container 80 |
| Config | `/volume1/docker/pihole/etc-pihole` → `/etc/pihole` |
| Env | `TZ` America/Chicago, `FTLCONF_dns_upstreams=1.1.1.1;1.0.0.1`, `FTLCONF_dns_listeningMode=ALL` |
| Capabilities | `SYS_NICE` |

The admin UI is `http://192.168.4.4:8053`. It is not published through Cloudflare Tunnel.

json-file log caps are `max-file: 10`, `max-size: 200k`. Pi-hole is not opted in to Watchtower. [watchtower.md](watchtower.md).

## Port 53

On 4 December 2026, host port 53 (tcp and udp, IPv4 and IPv6) was bound by Docker to this container. DSM was not listening on 53 at that time. How DSM was kept off that port is not recorded here.

## Clients

`FTLCONF_dns_listeningMode` is `ALL`. The mausbot container uses `192.168.4.4` as one of its resolvers, alongside 1.1.1.1. Which LAN DHCP clients point at Pi-hole is not recorded. Tailscale split DNS was a possible client path while a tailnet was in use. It is not in use now.

## Not in this repo

The web password and the project's `.env` stay on the NAS. Blocklists and local DNS overrides are also out of git.

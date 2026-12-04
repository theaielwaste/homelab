# OpenMausBot (mausbot)

Not a service in Container Manager project arr-compose. It runs as its own Compose project at `/volume1/docker/mausbot` (`docker-compose.yml`). The container is a local image, `mausbot-omb`, built from that directory. OpenMausBot v0.1.194 was running on 4 December 2026.

A LAN-only `openmausbot serve --lan` process.

## How it runs

| | |
| --- | --- |
| Image | `mausbot-omb` (built in `/volume1/docker/mausbot`) |
| Container | `mausbot` (Compose service `omb`) |
| Restart | `unless-stopped` |
| User | `1026:100` |
| Network | Compose project network `mausbot_default` |
| NAS port | 8799 → container 8799 |
| Data | `/volume1/docker/mausbot/data` → `/data` (`HOME=/data`) |
| Projects | `/volume1/docker/mausbot/projects` → `/projects` |
| DNS | 1.1.1.1 and 192.168.4.4 |
| Public URL | `http://192.168.4.4:8799` |

It is not opted in to Watchtower. [watchtower.md](watchtower.md).

## Reachability

On the LAN at port 8799. No Cloudflare Tunnel hostname is recorded for it. TODO: whether anything off the LAN should reach it.

## Not in this repo

`CURSOR_API_KEY` is supplied from a `.env` next to the compose file on the NAS. Do not commit that file, the image build context if it gains secrets, or anything under `data/`.

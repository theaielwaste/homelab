# Plex

Media server for `/volume1/data/media`. Image `linuxserver/plex:latest`, `network_mode: host`, `restart: always`. No `ports:` list. Host networking already binds 32400 on the NAS, and a published-port entry would be ignored.

## Mounts and claim

| | |
| --- | --- |
| Config | `/volume1/docker/appdata/plex` → `/config` |
| Library | `/volume1/data/media` → `/data/media` |
| `PLEX_CLAIM` | `${PLEX_CLAIM_TOKEN}` |
| `VERSION` | `${PLEX_VERSION}` (`docker`) |

`linuxserver/plex` reads `PLEX_CLAIM` and `VERSION`. `.env` stores the claim code as `PLEX_CLAIM_TOKEN` and passes it through under the name the image expects. Leave `PLEX_CLAIM_TOKEN` blank after the server is claimed. `PLEX_VERSION=docker` keeps the in-container updater from replacing the server. Plex is not opted in to Watchtower, so the 4 AM job will not pull a new image either. [watchtower.md](watchtower.md).

The custom server access URL, if you set one, is in Plex under Settings → Network. It is not a compose variable.

The DS218+ has a hardware transcoding engine (see [../hardware.md](../hardware.md)). TODO: whether this server is set to use it.

## Remote access

Plex is not behind the Cloudflare Tunnel. It was removed because Cloudflare's terms restrict video streaming through their proxy. Remote viewers use Plex's apps (TV and phone). Those apps use Plex's own remote access, not the tunnel. The router forwards no ports for this.

## Not in this repo

A live claim code, the Plex token, and the home-user list.

## TODO

- [ ] Hardware transcoding on or off

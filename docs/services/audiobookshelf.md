# Audiobookshelf

Audiobook and podcast server in arr-compose.

| | |
| --- | --- |
| Image | `ghcr.io/advplyr/audiobookshelf:latest` |
| Restart | `unless-stopped` |
| Network | `${NETWORK_MODE}` (`bridge`) |
| User | `${PUID}:${PGID}` (1027:65536) |
| NAS port | 13378 → container 13378 |
| Config | `/volume1/docker/appdata/audiobookshelf/config` → `/config` |
| Metadata | `/volume1/docker/appdata/audiobookshelf/metadata` → `/metadata` |
| Libraries | `/volume1/data/media/audiobooks` → `/audiobooks`, `/volume1/data/media/podcasts` → `/podcasts` |
| Env | `TZ` America/Chicago, `PORT=13378` |

json-file log limits match the rest of the project. Audiobookshelf is opted in to Watchtower. [watchtower.md](watchtower.md).

## Reachability

On the LAN: port 13378 on `192.168.4.4`. No public hostname for it is recorded in this repo. TODO: access from outside the LAN.

## Not in this repo

The Audiobookshelf user database and any API keys in the config directory.

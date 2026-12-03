# Seerr

Request and discovery UI for the library. Image: `ghcr.io/hotio/seerr`.

This stack runs Seerr. It does not run Overseerr. Opted in to Watchtower. On the default bridge, Seerr reaches Sonarr, Radarr, and the other published apps at `192.168.4.4` plus the host port. Plex is on the host network at `192.168.4.4:32400`.

## How it runs

| | |
| --- | --- |
| Image | `ghcr.io/hotio/seerr` |
| Restart | `unless-stopped` |
| Network | `${NETWORK_MODE}` (`bridge`) |
| NAS port | 5055 → container 5055 |
| Config | `/volume1/docker/appdata/seerr` → `/config` |
| Env | `PUID` 1027, `PGID` 65536, `TZ` America/Chicago, `UMASK` 002, `WEBUI_PORTS=5055/tcp` |

`security_opt: no-new-privileges:true` is set. There is no media mount. Seerr talks to Sonarr, Radarr, and Plex over the Docker bridge and the host.

## Not in this repo

API keys for Sonarr, Radarr, and Plex.

## TODO

- [ ] Which of those three apps are connected

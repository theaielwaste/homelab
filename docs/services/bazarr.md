# Bazarr

Subtitles for the library in arr-compose. Opted in to Watchtower. It mounts only `/volume1/data/media` at `/data/media`, not the download trees.

## Role

Bazarr writes subtitle files next to the media Plex plays. It mounts only the library tree, not the download folders.

## How it runs

| | |
| --- | --- |
| Image | `linuxserver/bazarr:latest` |
| Restart | `unless-stopped` |
| Network | `${NETWORK_MODE}` (`bridge`) |
| NAS port | 6767 → container 6767 |
| Config | `/volume1/docker/appdata/bazarr` → `/config` |
| Library | `/volume1/data/media` → `/data/media` |
| Env | `PUID` 1027, `PGID` 65536, `TZ` America/Chicago, `UMASK` 002, `CONFIG_DIR=/config`, `APP_DIR=/app` |

## Not in this repo

Subtitle-provider credentials.

## TODO

- [ ] Languages and providers
- [ ] Confirm it is linked to both Sonarr and Radarr

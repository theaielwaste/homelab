# Prowlarr

Indexer manager for Sonarr and Radarr. Config only. It does not mount `/volume1/data`.

## How it runs

| | |
| --- | --- |
| Image | `linuxserver/prowlarr:latest` |
| Restart | `unless-stopped` |
| Network | `${NETWORK_MODE}` (`bridge`) |
| NAS port | 9696 → container 9696 |
| Config | `/volume1/docker/appdata/prowlarr` → `/config` |
| Env | `PUID` 1027, `PGID` 65536, `TZ` America/Chicago, `UMASK` 002, `ARGS` empty |

## Not in this repo

Indexer API keys and the Prowlarr API key.

## TODO

- [ ] Which apps indexer sync is enabled for

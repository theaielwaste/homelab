# Tautulli

Plex statistics in arr-compose. It does not mount the media share.

## How it runs

| | |
| --- | --- |
| Image | `linuxserver/tautulli:latest` |
| Restart | `unless-stopped` |
| Network | `${NETWORK_MODE}` (`bridge`) |
| NAS port | 8181 → container 8181 |
| Config | `/volume1/docker/appdata/tautulli` → `/config` |
| Env | `PUID` 1027, `PGID` 65536, `TZ` America/Chicago, `UMASK` 002 |

Tautulli is opted in to Watchtower. [watchtower.md](watchtower.md).

## Not in this repo

The Plex token Tautulli stores, and webhook URLs.

## TODO

- [ ] Notification targets worth mentioning publicly

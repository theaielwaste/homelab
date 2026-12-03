# Radarr

Movie automation in arr-compose. Same `/data` mount and the same download-client host as Sonarr. Opted in to Watchtower.

## Role

Radarr sends usenet to SABnzbd (`192.168.4.4:8775`) and torrents to qBittorrent (`192.168.4.4:8090`). It mounts `/volume1/data` at `/data`. Imports hardlink. No remote path mapping. See [../downloads.md](../downloads.md).

Do not set a post-import category that moves the download. qBittorrent's seeding action stays Pause/Stop, not Remove. [qbittorrent.md](qbittorrent.md).

## How it runs

| | |
| --- | --- |
| Image | `linuxserver/radarr:latest` |
| Restart | `unless-stopped` |
| Network | `${NETWORK_MODE}` (`bridge`) |
| NAS port | 7878 |
| Config | `/volume1/docker/appdata/radarr` → `/config` |
| Data | `/volume1/data` → `/data` |
| Env | `PUID` 1027, `PGID` 65536, `TZ` America/Chicago, `UMASK` 002 |

## Not in this repo

The Radarr API key.

## TODO

- [ ] Root folder and quality profile

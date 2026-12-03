# Radarr

Movie automation in project arr-compose. Same import path as Sonarr.

## Role

Radarr sends usenet grabs to SABnzbd and torrent grabs to qBittorrent, then imports them with the same Remote Path Mappings as Sonarr. It mounts all of `/volume1/data` at `/data`, which is what makes the hardlink work. See [../downloads.md](../downloads.md).

## How it runs

| | |
| --- | --- |
| Image | `linuxserver/radarr:latest` |
| Restart | `unless-stopped` |
| Network | `${NETWORK_MODE}` (`bridge`) |
| NAS port | 7878 → container 7878 |
| Config | `/volume1/docker/appdata/radarr` → `/config` |
| Data | `/volume1/data` → `/data` |
| Env | `PUID` 1027, `PGID` 65536, `TZ` America/Chicago, `UMASK` 002 |

## Not in this repo

The Radarr API key and list credentials.

## TODO

- [ ] Root folder and quality profile
- [ ] Download client categories

# Sonarr

Series automation in project arr-compose.

## Role

Sonarr watches for episodes, sends usenet grabs to SABnzbd and torrent grabs to qBittorrent, and imports them into the library on `/volume1/data`. Import uses Remote Path Mappings so a hardlink stays on the one data share. See [../downloads.md](../downloads.md).

Prowlarr can feed it indexers. Bazarr can attach for subtitles. Quality profiles and categories are still only in the app.

## How it runs

| | |
| --- | --- |
| Image | `linuxserver/sonarr:latest` |
| Restart | `unless-stopped` |
| Network | `${NETWORK_MODE}` (`bridge`) |
| NAS port | 8989 → container 8989 |
| Config | `/volume1/docker/appdata/sonarr` → `/config` |
| Data | `/volume1/data` → `/data` |
| Env | `PUID` 1027, `PGID` 65536, `TZ` America/Chicago, `UMASK` 002 |

Log files are capped with the shared json-file limits in `.env`.

## Not in this repo

The Sonarr API key and indexer keys.

## TODO

- [ ] Root folder and quality profile, if they belong in a public note
- [ ] Download client categories

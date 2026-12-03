# Sonarr

Series automation in arr-compose. Opted in to Watchtower.

## Role

Sonarr sends usenet grabs to SABnzbd and torrent grabs to qBittorrent, then hardlinks the import into the library. It mounts `/volume1/data` at `/data`, which is the same mount those clients use, so there is no remote path mapping. Download client host is `192.168.4.4` (SABnzbd port 8775, qBittorrent port 8090). See [../downloads.md](../downloads.md).

## How it runs

| | |
| --- | --- |
| Image | `linuxserver/sonarr:latest` |
| Restart | `unless-stopped` |
| Network | `${NETWORK_MODE}` (`bridge`) |
| NAS port | 8989 |
| Config | `/volume1/docker/appdata/sonarr` → `/config` |
| Data | `/volume1/data` → `/data` |
| Env | `PUID` 1027, `PGID` 65536, `TZ` America/Chicago, `UMASK` 002 |

## Not in this repo

The Sonarr API key.

## TODO

- [ ] Root folder and quality profile, if they belong in a public note

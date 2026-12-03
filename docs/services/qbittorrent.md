# qBittorrent

Torrent client in arr-compose. It is not behind a VPN container. It is not opted in to Watchtower. See [watchtower.md](watchtower.md) and the `tun.ko` note in [../networking.md](../networking.md).

## Paths

The container mounts `/volume1/data` at `/data`, the same path Sonarr and Radarr use. No remote path mapping.

| | Path |
| --- | --- |
| Default save path | `/data/torrents` |
| Movies category | `/data/torrents/movies` |
| TV category | `/data/torrents/tv` |

## So Sonarr and Radarr can import

**Seeding Limits** action is **Pause torrent** / **Stop torrent**, not **Remove**. A remove can delete the files before the import.

Do not give Sonarr or Radarr a post-import category that moves those files. The import hardlinks from `/data/torrents/...` into the library on the same share.

## How it runs

| | |
| --- | --- |
| Image | `linuxserver/qbittorrent:latest` |
| Restart | `unless-stopped` |
| Network | `${NETWORK_MODE}` (`bridge`) |
| Web UI | NAS port 8090, `WEBUI_PORT` 8090 |
| Listen | 9854/tcp and 9854/udp on the NAS |
| Address the arrs use | `192.168.4.4:8090` |
| Config | `/volume1/docker/appdata/qbittorrent` → `/config` |
| Env | `PUID` 1027, `PGID` 65536, `TZ` America/Chicago |

json-file log limits match the other services. 9854 is a port on the NAS. The router is not forwarded to it.

Details: [../downloads.md](../downloads.md).

## Not in this repo

The web UI password.

# qBittorrent

Torrent download client in arr-compose. It is not behind a VPN container. Privoxy and the other VPN keys from the old `.env` are removed. See the `tun.ko` note in [../networking.md](../networking.md) if a VPN sidecar is added later.

## Role

Sonarr and Radarr send torrent grabs here. The client writes to `/downloads`, which is `/volume1/data/torrents` on the host. The arrs map that remote path `/downloads` to local path `/data/torrents`. See [../downloads.md](../downloads.md).

The web UI is port **8090** (`QBITTORRENT_WEBUI_PORT` and the `8090:8090/tcp` mapping). The project also publishes **9854/tcp** and **9854/udp** on the NAS. That is the listen port on the host. The home router is not forwarded for it.

json-file log limits match the other services. The mkdir comment in the compose file now says `qbittorrent`, which is the directory the volume already mounted. The old comment spelled it `qbittorent`.

## How it runs

| | |
| --- | --- |
| Image | `linuxserver/qbittorrent:latest` |
| Restart | `unless-stopped` |
| Network | `${NETWORK_MODE}` (`bridge`) |
| Config | `/volume1/docker/appdata/qbittorrent` → `/config` |
| Downloads | `/volume1/data/torrents` → `/downloads` |
| Env | `PUID` 1027, `PGID` 65536, `TZ` America/Chicago, `WEBUI_PORT` 8090 |

## Not in this repo

The web UI password.

## TODO

- [ ] Categories Sonarr and Radarr expect

# SABnzbd

Usenet download client in arr-compose. This project does not run NZBGet. The old `NZBGET_USER` and `NZBGET_PASS` entries were unused and are not in `.env.example`.

## Role

Sonarr and Radarr send usenet grabs here. Completed files land in `/downloads/usenet` inside this container, which is `/volume1/data/usenet/downloads` on the host. The arrs reach that directory through a remote path mapping (`/downloads/usenet` → `/data/usenet/downloads`). See [../downloads.md](../downloads.md).

## How it runs

| | |
| --- | --- |
| Image | `linuxserver/sabnzbd` (no tag pinned) |
| Restart | `always` |
| Network | `${NETWORK_MODE}` (`bridge`) |
| NAS ports | 8775 → container 8080, 9093 → container 9090 |
| Config | `/volume1/docker/appdata/sabnzbd` → `/config` |
| Complete | `/volume1/data/usenet/downloads` → `/downloads/usenet` |
| Incomplete | `/volume1/data/usenet/incomplete-downloads` → `/incomplete-downloads` |
| Env | `PUID` 1027, `PGID` 65536, `TZ` America/Chicago |

LinuxServer publishes 8080 as the web UI and 9090 as the second listener. This project maps them to 8775 and 9093 on the NAS.

## Not in this repo

The SABnzbd API key and news-server passwords.

## TODO

- [ ] Pin an image tag when Container Manager shows the one that is running

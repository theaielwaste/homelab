# SABnzbd

Usenet client in arr-compose. This project does not run NZBGet. SABnzbd is not opted in to Watchtower. See [watchtower.md](watchtower.md).

## Paths

The container mounts `/volume1/data` at `/data`, the same path Sonarr and Radarr use. No remote path mapping.

| | Path |
| --- | --- |
| Incomplete | `/data/usenet/incomplete-downloads` |
| Completed | `/data/usenet/downloads` |

Categories are relative to the completed folder. A category `tv` is `/data/usenet/downloads/tv`.

Sonarr and Radarr connect to `192.168.4.4` port **8775** (container port 8080). They are on the default bridge, so the service name `sabnzbd` does not resolve between them.

## How it runs

| | |
| --- | --- |
| Image | `linuxserver/sabnzbd` (no tag pinned) |
| Restart | `always` |
| Network | `${NETWORK_MODE}` (`bridge`) |
| NAS ports | 8775 → 8080, 9093 → 9090 |
| Config | `/volume1/docker/appdata/sabnzbd` → `/config` |
| Data | `/volume1/data` → `/data` |
| Env | `PUID` 1027, `PGID` 65536, `TZ` America/Chicago |

LinuxServer uses 8080 for the web UI and 9090 for the second listener. This project publishes them as 8775 and 9093.

json-file log limits match the other services. [../downloads.md](../downloads.md).

## Not in this repo

The SABnzbd API key and news-server passwords.

## TODO

- [ ] Pin an image tag when you want one other than the untagged `linuxserver/sabnzbd`

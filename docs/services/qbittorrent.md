# qBittorrent

Download client for the media pipeline.

## Role

Sonarr and Radarr hand grabs to qBittorrent. Finished files are stored under `DOWNLOADS_PATH`, which those apps also mount at `/downloads`, so they can import without a second copy step. TODO: categories, save paths inside the client, and whether anything besides Sonarr and Radarr uses it.

## Reachability

The template publishes only the web UI: `QBITTORRENT_PORT` to container port 8080. It does not publish a BitTorrent listen port and it does not ask the router to forward one.

TODO: how peer connectivity is handled on this NAS (unforwarded listen port, a VPN, or something else). Record the choice. Do not add a port forward to make the template match a guide.

The web UI password is not in git. LinuxServer images can require a password on first login. Set that in the client, not in the repo.

## Template

Service `qbittorrent`. Suggested image: `lscr.io/linuxserver/qbittorrent:<tag>`.

`WEBUI_PORT` inside the container is `8080` so it matches the template's port mapping. If Container Manager uses another container port, change both.

Mounts: `/config`, `DOWNLOADS_PATH` → `/downloads`.

## Not in this repo

The web UI password, any VPN credentials, and tracker cookies or passkeys.

## TODO

- [ ] Image tag, host path, host port
- [ ] Categories Sonarr and Radarr expect
- [ ] Listen-port / VPN choice
- [ ] Ratio and queue limits worth mentioning publicly

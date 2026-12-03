# arr-compose

[`docker-compose.yml`](docker-compose.yml) is the Container Manager project **arr-compose** on the DS218+. `.env` on the NAS is the copy of [`../.env.example`](../.env.example) with `PLEX_CLAIM` and `HOMEPAGE_ALLOWED_HOSTS` set to real values. Those two stay out of git.

The project runs Radarr, Sonarr, Bazarr, Prowlarr, SABnzbd, qBittorrent, Seerr, Tautulli, Unpackerr, Plex, and Homepage. It does not run Huntarr, Overseerr, Readarr, or NZBGet.

`PUID` is 1027 and `PGID` is 65536. Timezone is `America/Chicago`. Configs live under `/volume1/docker/appdata`. Media and downloads share `/volume1/data`.

Download paths and remote path mappings: [../docs/downloads.md](../docs/downloads.md).

## Changes from the NAS copy

Mirror these in Container Manager. The rest of the file matches the running project.

1. **Plex variables and ports.** The image is `linuxserver/plex`. That image reads `PLEX_CLAIM` and `VERSION`. It ignores the hotio names `PLEX_CLAIM_TOKEN`, `PLEX_ADVERTISE_URL`, `PLEX_NO_AUTH_NETWORKS`, and `PLEX_BETA_INSTALL`, so those are gone. The committed service sets `PLEX_CLAIM` from `.env` and `VERSION=docker`. Plex uses `network_mode: host`, which ignores a `ports:` list, so `32400:32400` is removed. Set the custom server access URL in Plex under Settings → Network (LAN `http://192.168.x.x:32400` and the public name, written here as `https://plex.example.com`). Clear `PLEX_CLAIM` after the server is claimed.

2. **Homepage and the Docker socket.** `/var/run/docker.sock` is mounted `:ro`. A read-only socket can still report everything the Docker API will answer. The tighter setup is a socket proxy (linuxserver's `socket-proxy` image, or `tecnativa/docker-socket-proxy`) that publishes only the read endpoints Homepage needs, with Homepage pointed at that proxy instead of the raw socket. `PUID` and `PGID` are dropped on Homepage because this image does not use them. Allowed hosts moved to `HOMEPAGE_ALLOWED_HOSTS` so the LAN address is not committed. Put the real `192.168.x.x:3000` value and the real homepage hostname back in `.env` on the NAS.

3. **Unused `.env` entries.** Removed, because nothing in this project reads them:
   - `NZBGET_USER` and `NZBGET_PASS` (usenet is SABnzbd, not NZBGet)
   - `VPN_ENABLED`, `VPN_PROVIDER`, `PORT_FORWARD`, `LAN_NETWORK`, `QBITTORRENT_ENABLE_PRIVOXY`, and the Privoxy port (no VPN container in arr-compose)
   - Notifiarr `HOSTNAME`

   The boot-time `tun.ko` note that sat above those VPN lines is kept in [../docs/networking.md](../docs/networking.md). It matters only if a VPN container is added later.

4. **Logging and two comments.** qBittorrent now uses the same json-file log cap as the other services (`max-file` / `max-size` from `.env`). The Unpackerr mkdir comment pointed at the Tautulli directory; the mount was already `${DOCKERCONFDIR}/unpackerr`, and the comment matches that. The qBittorrent mkdir comment spelled the directory `qbittorent`; the volume was already `qbittorrent`, and the comment matches that. If a folder was actually created under the misspelled name, move its contents to the path in the volume before recreating the container. Do not rename a directory the volume already uses.

5. **Compose `version` key.** The NAS file had no top-level `version:` key. None was added. Current Compose ignores it.

Host ports in this file are published on the NAS. They are not router forwards. See [../docs/networking.md](../docs/networking.md).

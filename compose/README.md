# arr-compose

[`docker-compose.yml`](docker-compose.yml) is the Container Manager project **arr-compose** on the DS218+. Copy [`../.env.example`](../.env.example) to `.env` beside it. `PLEX_CLAIM_TOKEN` stays empty after the first claim. Do not commit `.env`.

The project runs Radarr, Sonarr, Bazarr, Prowlarr, SABnzbd, qBittorrent, Seerr, Tautulli, Unpackerr, Plex, Audiobookshelf, dockerproxy, Homepage, Dozzle, and Watchtower. It does not run Huntarr, Overseerr, Readarr, or NZBGet. Customers From Hell clip hosting is a separate project: [../docs/services/custfromhell-clips.md](../docs/services/custfromhell-clips.md).

`PUID` is 1027, `PGID` is 65536, timezone `America/Chicago`. Configs are `/volume1/docker/appdata`. One data share, `/volume1/data`, is mounted at `/data` for SABnzbd, qBittorrent, Sonarr, Radarr, and Unpackerr. Audiobookshelf mounts `/volume1/data/media/audiobooks` and `/volume1/data/media/podcasts`. Paths and the qBittorrent seeding-limit setting: [../docs/downloads.md](../docs/downloads.md).

`NETWORK_MODE=bridge` is Docker's default bridge. Those containers reach each other at `192.168.4.4` and the published port, not by Compose service name. dockerproxy and Homepage are the exception: they have no `network_mode`, so Homepage calls `dockerproxy:2375`. [../docs/services/dockerproxy.md](../docs/services/dockerproxy.md).

Watchtower runs at 04:00 America/Chicago and only recreates containers that opt in. [../docs/services/watchtower.md](../docs/services/watchtower.md).

Every service uses the same json-file log cap (`DOCKERLOGGING_MAXFILE`, `DOCKERLOGGING_MAXSIZE`), including qBittorrent, dockerproxy, Homepage, Dozzle, Audiobookshelf, and Watchtower.

Plex is `linuxserver/plex` on the host network, with no `ports:` list. The container receives `PLEX_CLAIM` from `PLEX_CLAIM_TOKEN` (blank after the first claim) and `VERSION` from `PLEX_VERSION` (`docker`).

Dozzle listens on NAS port 8892. Auth is off, and the Docker socket is mounted read-only. [../docs/services/dozzle.md](../docs/services/dozzle.md).

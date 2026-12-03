# Unpackerr

Extracts archives under `/data` so Sonarr and Radarr can import the video file. Image: `ghcr.io/hotio/unpackerr`. Opted in to Watchtower. The mount is the whole share, `/volume1/data` → `/data`, same as the download clients.

## Role

Unpackerr mounts the whole data share, `/volume1/data` → `/data`, so it can see both `/data/usenet` and `/data/torrents`. It has no published port. `security_opt: no-new-privileges:true` is set.

The compose comment used to say `mkdir` the Tautulli directory. The volume was already `${DOCKERCONFDIR}/unpackerr`. The comment now matches the volume. On the NAS, configs belong in `/volume1/docker/appdata/unpackerr`.

## How it runs

| | |
| --- | --- |
| Image | `ghcr.io/hotio/unpackerr` |
| Restart | `unless-stopped` |
| Network | `${NETWORK_MODE}` (`bridge`) |
| Config | `/volume1/docker/appdata/unpackerr` → `/config` |
| Data | `/volume1/data` → `/data` |
| Env | `PUID` 1027, `PGID` 65536, `TZ` America/Chicago, `UMASK` 002 |

## TODO

- [ ] Which Sonarr and Radarr instances it is pointed at (API keys stay on the NAS)

# Plex

Media server. Plays the library Sonarr and Radarr fill in.

## Role

Plex reads media under `MEDIA_PATH` (mounted at `/data` in the template). Tautulli connects to it for history and statistics. Remote playback for my own devices can go over Tailscale to the NAS, which needs no router forward. A public path, if any, would be a Cloudflare hostname in front of Plex. TODO: which of those is actually used.

The DS218+ has a hardware transcoding engine (see [hardware.md](../hardware.md)). TODO: whether this Plex install is set to use it.

## Reachability

Template host port: `PLEX_PORT`, container port 32400. LAN or Tailscale. The template does not publish Plex's extra discovery ports.

`PLEX_CLAIM` in `.env` is a one-time claim token. Leave it empty after the server is claimed, and do not commit a used or unused token.

## Template

Service `plex`. Suggested image: `lscr.io/linuxserver/plex:<tag>`. If Container Manager runs `plexinc/pms-docker` instead, the paths inside the container differ. Change the volume targets before starting that image.

Mounts: `/config`, `MEDIA_PATH` → `/data`.

## Not in this repo

The Plex token, claim token, and home-user list.

## TODO

- [ ] Image and tag (LinuxServer versus official Plex image)
- [ ] Host path and host port
- [ ] Library folders, if they are not a single `MEDIA_PATH`
- [ ] Hardware transcoding on or off
- [ ] Remote access method (Tailscale, Cloudflare hostname, Plex relay, or a mix)

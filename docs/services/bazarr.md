# Bazarr

Subtitles for the media library.

## Role

Bazarr searches subtitle providers and saves files next to the media Sonarr and Radarr import, so Plex can pick them up. TODO: which providers are enabled, and which languages. Provider credentials stay on the NAS.

## Reachability

Template host port: `BAZARR_PORT`, container port 6767. LAN or Tailscale. TODO: public tunnel hostname, if one exists.

## Template

Service `bazarr`. Suggested image: `lscr.io/linuxserver/bazarr:<tag>`.

Mounts: `/config`, and `MEDIA_PATH` → `/data` so it can see the same files as Sonarr, Radarr, and Plex.

## Not in this repo

Provider API keys and the Bazarr API key.

## TODO

- [ ] Image tag, host path, host port
- [ ] Languages and providers
- [ ] Confirm it is linked to both Sonarr and Radarr

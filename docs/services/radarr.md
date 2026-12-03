# Radarr

Movie automation. Same pipeline as Sonarr, for films.

## Role

Radarr searches for movies, sends grabs to qBittorrent, and imports them into the library Plex reads. Prowlarr can supply indexers. Bazarr can supply subtitles.

TODO: root folder, quality profile, and download category.

## Reachability

Template host port: `RADARR_PORT`, container port 7878. LAN or Tailscale. TODO: public tunnel hostname, if one exists.

## Template

Service `radarr`. Suggested image: `lscr.io/linuxserver/radarr:<tag>`.

Mounts match Sonarr: `/config`, `MEDIA_PATH` → `/data`, `DOWNLOADS_PATH` → `/downloads`. See [sonarr.md](sonarr.md) for the note on splitting TV and movies.

## Not in this repo

The Radarr API key and list (Trakt, IMDb, and similar) credentials.

## TODO

- [ ] Image tag, host path, host port
- [ ] Root folder and quality profile
- [ ] Download client category

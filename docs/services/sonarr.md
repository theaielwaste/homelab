# Sonarr

Series automation. Part of the media pipeline on the DS218+.

## Role

Sonarr watches for series episodes, sends downloads to qBittorrent, and imports completed files into the library Plex reads. Bazarr can attach to it for subtitles. Prowlarr can feed it indexers.

TODO: root folders, quality profile, and the qBittorrent category actually configured. Those are local choices and are not in git.

## Reachability

Template host port: `SONARR_PORT`, container port 8989. LAN or Tailscale. TODO: public tunnel hostname, if one exists.

## Template

Service `sonarr`. Suggested image: `lscr.io/linuxserver/sonarr:<tag>`.

Mounts:

- config → `/config`
- `MEDIA_PATH` → `/data`
- `DOWNLOADS_PATH` → `/downloads`

Sonarr, Radarr, Bazarr, qBittorrent, and Plex share `MEDIA_PATH` in the template so imports land where Plex looks. TODO: split TV and movies into separate host paths if that is how the shares are actually laid out. One variable is a placeholder, not a claim that everything is a single folder.

## Not in this repo

The Sonarr API key, indexer keys, and release-profile tweaks.

## TODO

- [ ] Image tag, host path, host port
- [ ] Root folder and quality profile
- [ ] Download client category

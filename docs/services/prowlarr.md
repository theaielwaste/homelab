# Prowlarr

Indexer manager for the media pipeline.

## Role

Prowlarr holds indexer definitions and can sync them to Sonarr and Radarr, so those apps are not configured one by one. TODO: confirm sync is turned on for both, and name the apps it is connected to. Indexer names and API keys stay on the NAS.

## Reachability

Template host port: `PROWLARR_PORT`, mapped to container port 9696. Use it over the LAN or Tailscale. TODO: whether any Cloudflare hostname points at Prowlarr. This template leaves admin UIs off the public tunnel until that list exists.

## Template

Service `prowlarr`. Suggested image: `lscr.io/linuxserver/prowlarr:<tag>`. Config mounts at `/config`. `PUID` and `PGID` come from `.env`.

## Not in this repo

Indexer API keys, FlareSolverr or proxy settings if any, and the Prowlarr API key.

## TODO

- [ ] Image tag, host path, host port
- [ ] Which apps indexer sync is enabled for

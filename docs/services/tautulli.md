# Tautulli

Plex analytics: watch history, recently added, and notification hooks.

## Role

Tautulli talks to the Plex server. It does not store media. TODO: which notifications are turned on (none are recorded here).

## Reachability

Template host port: `TAUTULLI_PORT`, container port 8181. LAN or Tailscale. TODO: public tunnel hostname, if one exists. The Plex connection details stay in Tautulli's own config on disk.

## Template

Service `tautulli`. Suggested image: `lscr.io/linuxserver/tautulli:<tag>`. Config mounts at `/config`.

## Not in this repo

The Plex token Tautulli stores, and any webhook URLs.

## TODO

- [ ] Image tag, host path, host port
- [ ] Notification targets worth mentioning publicly

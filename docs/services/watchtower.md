# Watchtower

Pulls new images and recreates opted-in containers. Image `nickfedor/watchtower:latest`. Schedule `0 0 4 * * *` (6-field cron, seconds first): 04:00 America/Chicago, every day. `WATCHTOWER_CLEANUP=true` deletes the old image after a successful update. `WATCHTOWER_LABEL_ENABLE=true` skips any container that does not opt in. `WATCHTOWER_INCLUDE_RESTARTING=true` is set.

Watchtower mounts `/var/run/docker.sock` read-write. It needs the write side to recreate containers. It publishes no ports. It has no `network_mode`, so it sits on the Compose project network, and it does not use that network to reach the other apps. The socket is enough.

json-file log limits match the rest of the project.

## Opted in

Label `com.centurylinklabs.watchtower.enable=true`:

- Radarr, Sonarr, Bazarr, Prowlarr
- Seerr, Tautulli, Unpackerr
- Audiobookshelf, Dozzle
- dockerproxy, Homepage

## Not opted in

These have no enable label. Watchtower leaves them alone.

| Container | Why it is left out |
| --- | --- |
| SABnzbd | Download client. A 4 AM recreate drops the active usenet connections. Update it by pulling the image yourself. |
| qBittorrent | Download client, and it is seeding. Seeding limits are set to pause or stop a finished torrent so Sonarr and Radarr can import it. Removing that torrent, or restarting the client on a schedule, gets in the way of that import. |
| Plex | Host network, and it is what is playing. `PLEX_VERSION=docker` keeps the linuxserver image from updating Plex from inside the container. Leaving the Watchtower label off keeps the 4 AM job from doing it either. |
| Watchtower | No enable label, and label-enable is on, so it does not update itself. The schedule stays on the image you installed. |

These separate Compose projects also have no enable label, so Watchtower leaves them alone: custfromhell-clips, custfromhell-upload, cloudflared, Pi-hole, OpenMausBot, and OpenCode.

## Not in this repo

Nothing secret. The schedule and the label are the whole policy.

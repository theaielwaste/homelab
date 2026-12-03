# Plex

Media server for `/volume1/data/media`. Image `linuxserver/plex:latest`, `network_mode: host`, `restart: always`.

## Role

Plex plays the library Sonarr and Radarr fill. Tautulli connects to it for history. The library mount is `/volume1/data/media` → `/data/media`. Config is `/volume1/docker/appdata/plex` → `/config`.

The DS218+ has a hardware transcoding engine (see [../hardware.md](../hardware.md)). TODO: whether this server is set to use it.

## linuxserver variables

`linuxserver/plex` reads `PLEX_CLAIM` and `VERSION`. This project sets `VERSION=docker` and takes `PLEX_CLAIM` from `.env`.

It does not read hotio's `PLEX_CLAIM_TOKEN`, `PLEX_ADVERTISE_URL`, `PLEX_NO_AUTH_NETWORKS`, or `PLEX_BETA_INSTALL`. Those were removed. See [../../compose/README.md](../../compose/README.md).

`PLEX_CLAIM` is a one-time code from `https://plex.tv/claim`. Clear it in `.env` on the NAS after the server is on the account. The example file has `CHANGEME` and must not be committed with a real code.

## Network

Host networking means Plex binds 32400 on the NAS itself. A `ports:` entry is ignored in that mode, so the committed file does not have one.

The custom server access URL is set in Plex under Settings → Network, not in compose. In this repo that URL is described as `http://192.168.x.x:32400` plus `https://plex.example.com`. The real hostname stays on the NAS.

Playback from my own devices can use Tailscale to the NAS, which needs no router forward. A public name, if one is published, is the Cloudflare hostname above.

## Not in this repo

The Plex token, a live claim code, and the home-user list.

## TODO

- [ ] Hardware transcoding on or off
- [ ] Whether remote playback is Tailscale, the public name, Plex's relay, or a mix

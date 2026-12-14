# Networking and remote access

Cloudflare Tunnel publishes the HTTP names that are public. The home router does not forward ports. LAN clients use the NAS address directly. Remote administration of DSM and SSH is a TODO. Tailscale used to be that path. This NAS does not run it now.

## Cloudflare Tunnel

`cloudflared` is not a service in the arr-compose project. It still runs on the NAS as an outbound connector for Cloudflare Tunnel. Public names stay in the Cloudflare dashboard. There is no tunnel token in this project's `.env`. Homepage's allowed host is the LAN address `192.168.4.4:3550`, not a public name.

Recorded public hostnames:

- `clips.theaielwaste.io` → custfromhell-clips on NAS port 8099
- `clips-up.theaielwaste.io` → custfromhell-upload on NAS port 8098

[services/custfromhell-clips.md](services/custfromhell-clips.md), [services/cloudflared.md](services/cloudflared.md).

TODO:

- [ ] Tunnel name
- [ ] Any other public hostnames and which container each one targets
- [ ] Whether the personal site theaielwaste.io is served by this tunnel or hosted elsewhere (the site links to this repo; that does not by itself say the NAS serves the site)

## Plex

Plex is not behind the Cloudflare Tunnel. It was removed because Cloudflare's terms restrict video streaming through their proxy. Remote viewers use Plex's apps. Those apps use Plex's own remote access. That path is not the tunnel. The router forwards no ports for it.

Details: [services/plex.md](services/plex.md).

## Pi-hole

Pi-hole is a separate Compose project, not part of arr-compose. It binds host port **53** (tcp and udp) and serves the admin UI on **8053**. Upstream resolvers are Cloudflare DNS (`1.1.1.1` and `1.0.0.1`). Listening mode is `ALL`. On 4 December 2026, port 53 on the NAS was held by the Pi-hole container, not by DSM. Details: [services/pihole.md](services/pihole.md).

Which clients actually use it is only partly known. The OpenMausBot container lists `192.168.4.4` as one of its DNS servers. Which LAN DHCP clients point at Pi-hole is still a TODO.

## Tailscale (no longer used)

This NAS used to be on a tailnet, with MagicDNS names, device ACLs, and remote management of DSM and the Docker stack. That is not the current setup. Auth keys were never stored in this repo. Tailscale is still an option if you want a private path to a machine like this one. This document does not describe a replacement.

TODO:

- [ ] How DSM and SSH are reached from outside the LAN

## No open ports

The home router does not forward inbound ports for this homelab. That includes:

- SSH (TCP 22, or whatever SSH port DSM is set to)
- DSM (TCP 5000 and 5001)
- Container web ports, including qBittorrent's web UI on NAS port 8090
- qBittorrent's listen port. The compose file publishes **9854/tcp** and **9854/udp** on the NAS. That is a host port, not a router forward. Peers on the internet still need a forward or UPnP to reach it, and this design does not add one.

qBittorrent in arr-compose is not inside a VPN container. The old `.env` had `VPN_ENABLED=false` and a block of Privoxy, port-forward, and `LAN_NETWORK` keys that no service read. Those keys are not in `.env.example`.

TODO:

- [ ] Router make and model, if it is worth publishing
- [ ] Confirm the router forward list and UPnP stay off, including for NAS port 9854
- [ ] QuickConnect and Synology DDNS: say whether each is on. They are separate from Cloudflare Tunnel.

## LAN

The DS218+ has a single 1GbE port. SMB shares are served from DSM. The stack's LAN address is **192.168.4.4**.

Services with `network_mode: bridge` (`NETWORK_MODE` in `.env`) join Docker's default bridge. They do not get Compose DNS names for each other. Sonarr, Radarr, Seerr, and the other bridged apps use `192.168.4.4` and the published port (SABnzbd 8775, qBittorrent 8090, and the rest of the table in the README).

dockerproxy and Homepage do not set `network_mode`. They are on the Compose project network, and Homepage's `docker.yaml` points at `dockerproxy` port 2375. Watchtower uses the Docker socket and does not call the other containers by name.

## tun.ko, if a VPN container is added later

arr-compose does not run a VPN container. The previous `.env` kept this DSM note next to the unused VPN keys, and it is the part worth keeping:

If a torrent VPN client's GUI is blank, load the tunnel module:

```bash
sudo insmod /lib/modules/tun.ko
```

If that is not enough:

```bash
sudo insmod /lib/modules/iptable_mangle.ko
```

To survive reboot: Control Panel → Task Scheduler → Create → Triggered Task → User-defined script. User **root**, event **Boot-up**, enabled. Script: `insmod /lib/modules/tun.ko` and, if you needed it, `insmod /lib/modules/iptable_mangle.ko`.

That task is not created by cloning this repo. Skip it while qBittorrent runs without a VPN sidecar.

## Where SSH fits

SSH listens on DSM for administration from one desktop, with key-only authentication. The firewall rule and the reason DSM updates can undo it are documented in [ssh-hardening-dsm7.md](ssh-hardening-dsm7.md).

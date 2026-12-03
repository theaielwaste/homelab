# Networking and remote access

Two paths reach services on the DS218+. Neither one depends on a port forward on the home router.

## Tailscale

The NAS, a Mac, a Windows PC, a Linux machine, and an iOS device are on one tailnet. That list is the one recorded in this repo. TODO: hostnames for each node.

What is in use:

- **MagicDNS**, so nodes have names.
- **Device ACLs.** The policy is enabled. The policy text is not in git. TODO: describe the intent in a sentence or two (which devices may reach the NAS). Leave auth keys and raw device lists out of the public repo if you would rather keep them private.
- **Remote management** of DSM and the Docker stack over the tailnet.

Tailscale auth keys are not stored here. A reinstall should use a one-time key that stays on the machine doing the join.

TODO:

- [ ] MagicDNS name of the NAS
- [ ] Whether the NAS is a subnet router or an exit node (not recorded; do not assume either)
- [ ] Whether Pi-hole (not part of arr-compose) is the tailnet's split DNS resolver, the LAN resolver, or both
- [ ] Tailscale package build installed on DSM

## Cloudflare Tunnel

`cloudflared` is not a service in the arr-compose project. The original overview still lists it as the outbound connector for Cloudflare Tunnel. Public names are routed in Cloudflare. The committed examples of those names are `plex.example.com` and `hp.example.com`. Real hostnames stay in the Cloudflare dashboard and in `.env` on the NAS (`HOMEPAGE_ALLOWED_HOSTS`), not in git. There is no tunnel token in this project's `.env`.

TODO:

- [ ] Tunnel name
- [ ] Public hostnames and which container each one targets
- [ ] Whether the personal site theaielwaste.io is served by this tunnel or hosted elsewhere (the site links to this repo; that does not by itself say the NAS serves the site)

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

The DS218+ has a single 1GbE port. SMB shares are served from DSM. The NAS LAN address is written in this repo as `192.168.x.x` (Homepage's allowed hosts, and the Sonarr/Radarr remote-path host). The real address stays on the NAS.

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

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
- [ ] Whether Pi-hole is the tailnet's split DNS resolver, the LAN resolver, or both
- [ ] Tailscale package build installed on DSM

## Cloudflare Tunnel

`cloudflared` runs as a container and dials out to Cloudflare. Public DNS names that should hit the homelab are routed in Cloudflare to that tunnel. The connector authenticates with `CLOUDFLARE_TUNNEL_TOKEN` from `.env`. Ingress hostnames live in the Cloudflare dashboard with a token-based tunnel, so they are not committed.

TODO:

- [ ] Tunnel name
- [ ] Public hostnames and which container each one targets
- [ ] Whether the personal site theaielwaste.io is served by this tunnel or hosted elsewhere (the site links to this repo; that does not by itself say the NAS serves the site)

## No open ports

The home router does not forward inbound ports for this homelab. That includes:

- SSH (TCP 22, or whatever SSH port DSM is set to)
- DSM (TCP 5000 and 5001)
- Container web ports and Pi-hole DNS
- A BitTorrent listen port

qBittorrent can still download without a forwarded listen port. TODO: record whether peer connectivity is left unforwarded, or whether some other choice (a VPN on the download client, a private tracker, and so on) is in place. Do not add a forward just to match a template.

TODO:

- [ ] Router make and model, if it is worth publishing
- [ ] Confirm the port-forward and UPnP settings on that router after the next change
- [ ] QuickConnect and Synology DDNS: say whether each is on. They are separate from Cloudflare Tunnel.

## LAN

The DS218+ has a single 1GbE port. SMB shares are served from DSM. TODO: Wi-Fi gear, VLANs if any, and the LAN addressing plan. None of that is in git, and real addresses should stay out of this repo.

## Where SSH fits

SSH listens on DSM for administration from one desktop, with key-only authentication. The firewall rule and the reason DSM updates can undo it are documented in [ssh-hardening-dsm7.md](ssh-hardening-dsm7.md).

# Homelab

**Andrew Bell** · Technical Support Engineer & Automation Specialist

Shareable map of the homelab linked from [theaielwaste.io](https://theaielwaste.io). I run Docker in Synology Container Manager on a DS218+. Cloudflare Tunnel publishes the HTTP names I want public. The home router does not forward ports. I used Tailscale here for a while. I don't run it on this NAS now.

[GitHub](https://github.com/theaielwaste) · [Hardware](docs/hardware.md) · [Networking](docs/networking.md) · [Backups](docs/backups.md) · [Deploy](docs/deploy.md) · [SSH on DSM 7](docs/ssh-hardening-dsm7.md)

B.A. Computer Science, University of Iowa. Open to hybrid technical support and automation roles. This repo is the public view of a system I operate: the services below are real, and anything that was never written down is marked TODO instead of filled in.

## Architecture

The media stack is one Container Manager project, **arr-compose**. Cloudflare Tunnel publishes the HTTP names I want public. The router does not forward ports. cloudflared, Pi-hole, Customers From Hell clips, OpenMausBot, and OpenCode each run as their own Compose project. Plex is not on the tunnel. I took it off because Cloudflare's terms restrict video streaming through their proxy. TV and phone apps use Plex's own remote access. How I administer the NAS from outside the LAN is a TODO. I used Tailscale for that. I don't run it on this NAS now.

<img alt="Homelab architecture. Internet reaches the DS218+ through Cloudflare Tunnel. Plex apps use Plex remote access, not the tunnel. The home router forwards no ports." src="docs/diagrams/homelab.svg">

Diagram source: [docs/diagrams/homelab.d2](docs/diagrams/homelab.d2). A new service is one line in the right group.

How a file moves:

1. **Prowlarr** holds indexers for **Sonarr** (series) and **Radarr** (movies).
2. Usenet grabs go to **SABnzbd**. Torrent grabs go to **qBittorrent** (web UI on port 8090).
3. **Unpackerr** extracts archives on `/volume1/data`.
4. Sonarr and Radarr import from those same `/data` paths and hardlink. Remote path mappings are not used. Details: [docs/downloads.md](docs/downloads.md).
5. **Bazarr** writes subtitles next to the media. **Plex** (`linuxserver/plex`, host network) plays `/volume1/data/media`.
6. **Seerr** takes requests. **Tautulli** records Plex. **Homepage** reads container stats through **dockerproxy**. **Dozzle** tails container logs. **Watchtower** updates opted-in containers at 4 AM.

This project does not run Huntarr, Overseerr, Readarr, or NZBGet. Indexer names and quality profiles are not in git.

## Hardware

| Item | Detail |
| --- | --- |
| NAS | Synology DS218+ |
| Volume | 2-bay SHR, Btrfs |
| On the box | Container Manager, SMB shares, backups, SSH |

Published model specs (CPU, memory slots, ports) and the TODOs for this unit's disks and DSM build are in [docs/hardware.md](docs/hardware.md).

## Services

Container Manager project **arr-compose**. Config root `/volume1/docker/appdata`. Data share `/volume1/data`. `PUID` 1027, `PGID` 65536, `America/Chicago`.

| Service | What it does | Published on the NAS |
| --- | --- | --- |
| [Prowlarr](docs/services/prowlarr.md) | Indexers for Sonarr and Radarr | 9696 |
| [Sonarr](docs/services/sonarr.md) | Series | 8989 |
| [Radarr](docs/services/radarr.md) | Movies | 7878 |
| [Bazarr](docs/services/bazarr.md) | Subtitles | 6767 |
| [SABnzbd](docs/services/sabnzbd.md) | Usenet downloads | 8775 → container 8080, 9093 → 9090 |
| [qBittorrent](docs/services/qbittorrent.md) | Torrent downloads | Web UI 8090, listen 9854 tcp/udp |
| [Unpackerr](docs/services/unpackerr.md) | Extracts archives under `/volume1/data` | No port |
| [Seerr](docs/services/seerr.md) | Requests (`ghcr.io/hotio/seerr`) | 5055 |
| [Plex](docs/services/plex.md) | Media server, host network | 32400 on the host |
| [Tautulli](docs/services/tautulli.md) | Plex statistics | 8181 |
| [Audiobookshelf](docs/services/audiobookshelf.md) | Audiobooks and podcasts | 13378 |
| [dockerproxy](docs/services/dockerproxy.md) | Read-only Docker API for Homepage | No host port. Homepage uses `dockerproxy:2375` |
| [Homepage](docs/services/homepage.md) | Dashboard | 3550. Allowed host `192.168.4.4:3550` |
| [Dozzle](docs/services/dozzle.md) | Live container logs | 8892 → container 8080 |
| [Watchtower](docs/services/watchtower.md) | Image updates for opted-in containers | 04:00 America/Chicago. No host port |

Services that are not part of arr-compose:

- [Pi-hole](docs/services/pihole.md) — DNS on host port 53, admin UI on 8053
- [cloudflared](docs/services/cloudflared.md) — outbound Cloudflare Tunnel connector
- [custfromhell-clips](docs/services/custfromhell-clips.md) — nginx on 8099 and WebDAV on 8098, published at clips.theaielwaste.io and clips-up.theaielwaste.io
- [OpenMausBot](docs/services/mausbot.md) — LAN app on 8799
- [OpenCode](docs/services/opencode.md) — LAN app on 4096

## Networking and remote access

- **Cloudflare Tunnel** publishes the HTTP names I want public. It does not need an inbound port. The connector is not a service in arr-compose. Hostnames stay in Cloudflare, not in this repo, except for the clip hostnames recorded in [docs/services/custfromhell-clips.md](docs/services/custfromhell-clips.md).
- **Plex** is not on the tunnel. Cloudflare's terms restrict video streaming through their proxy, so I took it off. Remote viewers use Plex's apps.
- **The router forwards no ports.** SSH, DSM, and container UIs are not on the public internet. SSH is key-only and limited by the DSM firewall. Write-up: [docs/ssh-hardening-dsm7.md](docs/ssh-hardening-dsm7.md).
- **Tailscale** is what I used for a while for remote admin. I don't run it on this NAS now. It is still an option if you want a private path of your own. MagicDNS and device ACLs were part of that setup. The ACL text was never in this repo. How I reach DSM and SSH from outside the LAN is a TODO.

Details, including what is still unknown: [docs/networking.md](docs/networking.md).

## Backups

The volume is SHR on Btrfs. SHR tolerates a single disk failure. It is not a backup. A second copy is a daily pull from the NAS onto the Windows desktop's D: drive (`D:\NAS-Backup`), scheduled at 03:00 America/Chicago through WSL. The first scheduled run, on 4 December 2026, failed while seeding that day's snapshot. Details and the open fixes: [docs/backups.md](docs/backups.md).

## Repository layout

```
.
├── README.md
├── .env.example          # arr-compose values; PLEX_CLAIM_TOKEN left blank
├── .gitignore            # ignores .env, keys, tokens, overrides
├── .github/
│   └── workflows/
│       └── render-diagram.yml
├── compose/
│   ├── docker-compose.yml
│   └── README.md
├── docs/
│   ├── hardware.md
│   ├── downloads.md
│   ├── networking.md
│   ├── backups.md
│   ├── deploy.md
│   ├── ssh-hardening-dsm7.md
│   ├── diagrams/
│   │   ├── homelab.d2
│   │   ├── homelab.svg
│   │   └── icons/
│   └── services/
└── scripts/
    ├── README.md
    └── reapply-sshd-hardening.sh
```

Automation in Bash, Zsh, and PowerShell is part of how I work. Those scripts are not exported here yet. [scripts/README.md](scripts/README.md) says what belongs in that folder. The only script checked in today re-applies SSH hardening after a DSM update, and only when someone runs it on the NAS.

## Deploy

The stack runs as Container Manager project `arr-compose`. Differences between this file and the copy on the NAS are listed in [compose/README.md](compose/README.md) so they can be mirrored there.

1. Copy `.env.example` to `.env` next to the compose file. `PLEX_CLAIM_TOKEN` is filled only for the first Plex claim, then left blank. `HOMEPAGE_ALLOWED_HOSTS` is `192.168.4.4:3550`.
2. From `compose/`, run `docker compose --env-file ../.env config`.
3. Update the existing `arr-compose` project. Do not start a second project with the same container names.

Full steps and the rollback note: [docs/deploy.md](docs/deploy.md).

## Secrets

Passwords, tunnel tokens, the Plex claim code, and web UI credentials do not belong in git. A Tailscale auth key does not belong here either. I don't run Tailscale on this NAS now. `.env.example` leaves `PLEX_CLAIM_TOKEN` empty. `.gitignore` ignores `.env`, `.env.*` (except `.env.example`), private keys, `authorized_keys`, and common credential filenames. The NAS LAN address used by the stack is `192.168.4.4`. The desktop address in the SSH firewall rule is not in this repo.

## Skills this repo shows

Docker · Linux · macOS · Windows · Bash · Zsh · PowerShell · YAML · Networking · DNS · Cloudflare Tunnel · Synology DSM · File systems · Documentation · Troubleshooting · Automation

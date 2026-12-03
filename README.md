# Homelab

**Andrew Bell** · Technical Support Engineer & Automation Specialist

Shareable map of the homelab linked from [theaielwaste.io](https://theaielwaste.io). I run Docker in Synology Container Manager on a DS218+, with Tailscale for remote access and Cloudflare Tunnel for selected external HTTP. The home router does not forward ports.

[GitHub](https://github.com/theaielwaste) · [Hardware](docs/hardware.md) · [Networking](docs/networking.md) · [Backups](docs/backups.md) · [Deploy](docs/deploy.md) · [SSH on DSM 7](docs/ssh-hardening-dsm7.md)

B.S. Computer Science, University of Iowa. Open to hybrid technical support and automation roles. This repo is the public view of a system I operate: the services below are real, and anything that was never written down is marked TODO instead of filled in.

## Architecture

Remote admin stays on the tailnet. Cloudflare reaches only `cloudflared`. Which public hostnames the tunnel serves are not listed here (TODO). Pi-hole, DSM, and SSH are for the LAN and the tailnet.

```mermaid
flowchart TB
  internet[Internet]
  router["Home router · no inbound port forwards"]
  cf["Cloudflare DNS and Tunnel"]

  subgraph tailnet ["Tailscale · MagicDNS · device ACLs"]
    clients["macOS, Windows, Linux, iOS"]
  end

  subgraph nas ["Synology DS218+ · 2-bay SHR · Btrfs"]
    dsm["DSM 7 · SMB · backups · firewall · SSH"]
    cloudflared[cloudflared]
    pihole[Pi-hole]
    media["Media pipeline<br/>Prowlarr, Sonarr, Radarr, Bazarr, qBittorrent, Plex"]
    observe["Tautulli · Dozzle"]
  end

  internet --> cf --> cloudflared
  internet --- router --- dsm
  clients -->|"tailnet"| dsm
  dsm --> cloudflared
  dsm --> pihole
  dsm --> media
  dsm --> observe
```

The media pipeline, in the order these apps are meant to work:

1. **Prowlarr** keeps indexers and hands them to Sonarr and Radarr.
2. **Sonarr** (series) and **Radarr** (movies) send grabs to **qBittorrent**.
3. Completed downloads are imported into the library folders **Plex** reads.
4. **Bazarr** handles subtitles for that library.
5. **Tautulli** reads Plex activity. **Dozzle** reads container logs.

Indexer names, root folders, and quality profiles are not in git. TODO: record them in the service notes if they belong in a public portfolio.

## Hardware

| Item | Detail |
| --- | --- |
| NAS | Synology DS218+ |
| Volume | 2-bay SHR, Btrfs |
| On the box | Container Manager, SMB shares, backups, SSH |
| Tailnet | macOS, Windows, Linux, iOS, and the NAS |

Published model specs (CPU, memory slots, ports) and the TODOs for this unit's disks and DSM build are in [docs/hardware.md](docs/hardware.md).

## Services

| Service | What it does | Notes |
| --- | --- | --- |
| [cloudflared](docs/services/cloudflared.md) | Outbound tunnel for HTTP I choose to publish | Token stays in `.env` |
| [Pi-hole](docs/services/pihole.md) | Network-wide DNS filtering | TODO: which clients use it |
| [Prowlarr](docs/services/prowlarr.md) | Indexer manager for the media apps | |
| [Sonarr](docs/services/sonarr.md) | Series automation | |
| [Radarr](docs/services/radarr.md) | Movie automation | |
| [Bazarr](docs/services/bazarr.md) | Subtitles | |
| [qBittorrent](docs/services/qbittorrent.md) | Download client | Web UI only in the template |
| [Plex](docs/services/plex.md) | Media server | |
| [Tautulli](docs/services/tautulli.md) | Plex statistics | |
| [Dozzle](docs/services/dozzle.md) | Live container logs | Docker socket is read-only |

## Networking and remote access

- **Tailscale** connects the NAS and my devices (macOS, Windows, Linux, iOS). MagicDNS provides names. Device ACLs limit who can talk to whom. The ACL text is not in this repo.
- **Cloudflare Tunnel** (`cloudflared`) makes outbound connections for public HTTP names. DNS for those names is routed at Cloudflare. No inbound hole is required for the tunnel.
- **The router forwards no ports.** SSH, DSM, and container UIs are not exposed on the public internet by the router. SSH is key-only and limited by the DSM firewall. Write-up: [docs/ssh-hardening-dsm7.md](docs/ssh-hardening-dsm7.md).

Details, including what is still unknown: [docs/networking.md](docs/networking.md).

## Backups

The DS218+ runs backups, and the volume is SHR on Btrfs. SHR tolerates a single disk failure. It is not a backup. The job name, schedule, offsite copy, and last restore test are not recorded in git yet. [docs/backups.md](docs/backups.md).

## Repository layout

```
.
├── README.md
├── .env.example          # blank variables, safe to commit
├── .gitignore            # ignores .env, keys, tokens, overrides
├── compose/
│   ├── docker-compose.yml
│   └── README.md
├── docs/
│   ├── hardware.md
│   ├── networking.md
│   ├── backups.md
│   ├── deploy.md
│   ├── ssh-hardening-dsm7.md
│   └── services/
└── scripts/
    ├── README.md
    └── reapply-sshd-hardening.sh
```

Automation in Bash, Zsh, and PowerShell is part of how I work. Those scripts are not exported here yet. [scripts/README.md](scripts/README.md) says what belongs in that folder. The only script checked in today re-applies SSH hardening after a DSM update, and only when someone runs it on the NAS.

## Deploy

The stack runs in Container Manager. To review or recreate it from this template:

1. Copy `.env.example` to `.env` and fill in every TODO from the live NAS.
2. From `compose/`, run `docker compose config` and read the resolved file.
3. Start it with Container Manager or `docker compose up -d` over SSH on the tailnet.

Full steps and the rollback note: [docs/deploy.md](docs/deploy.md).

## Secrets

Passwords, tunnel tokens, Tailscale auth keys, and web UI credentials do not belong in git. `.gitignore` ignores `.env`, `.env.*` (except `.env.example`), private keys, `authorized_keys`, and common credential filenames. The Compose file requires those values at runtime and ships with none of them.

## Skills this repo shows

Docker · Linux · macOS · Windows · Bash · Zsh · PowerShell · YAML · Networking · DNS · Tailscale · Cloudflare Tunnel · Synology DSM · File systems · Documentation · Troubleshooting · Automation

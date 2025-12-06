# 🏠 Homelab Overview  
**Synology DS218+ • Docker Stack • Tailscale Mesh VPN**

This repository documents my homelab environment, including Docker services, NAS configuration, and remote-access networking built for learning, automation, and system reliability.

---

## 🐳 Docker Stack (Synology Container Manager)
Containers running on my DS218+:

- **Cloudflared** – secure remote ingress  
- **Pi-hole** – network-wide DNS filtering  
- **Sonarr / Radarr / Bazarr / Prowlarr** – automated media pipeline  
- **Plex** – media server  
- **qBittorrent** – download client  
- **Tautulli** – Plex analytics  
- **Dozzle** – real-time logs  

### Skills Demonstrated
- Container networking  
- Volumes & persistent storage  
- Resource monitoring  
- Troubleshooting container issues  
- Automation & scripting  

---

## 📦 Synology DS218+ Configuration
- **Storage:** 2-Bay SHR (Btrfs)  
- **Services:** Docker, SMB shares, backups  
- **Tasks:** configuration, maintenance, troubleshooting  

---

## 🌐 Tailscale Mesh VPN Network
Devices connected: macOS, Windows, Linux, iOS, Synology NAS  

Features:
- MagicDNS  
- Device ACLs  
- Zero-trust secure access  
- Remote management of NAS + Docker stack  

---

## 🧩 Skills
Docker • Linux • macOS • Windows • Bash • Zsh • PowerShell • YAML • Networking • File Systems • System Administration • Troubleshooting • Automation

---

## 📐 Architecture Diagram
```mermaid
flowchart TD

    Internet(["🌐 Internet"])
    TS(["🔐 Tailscale Mesh VPN"])

    mac(["💻 macOS"])
    win(["🖥️ Windows"])
    lin(["🐧 Linux"])

    NAS(["🗄️ Synology DS218+"])
    Docker(["🐳 Docker Stack<br/>Plex · Sonarr · Radarr · Pi-hole"])

    Internet --> TS
    TS --> mac
    TS --> win
    TS --> lin
    TS --> NAS
    NAS --> Docker



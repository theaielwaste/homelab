# Downloads and the library

Sonarr, Radarr, SABnzbd, qBittorrent, and Unpackerr all mount the same share at the same path: `/volume1/data` → `/data`. A completed download and the library folder are one filesystem, so Sonarr and Radarr hardlink instead of copying.

Remote path mappings in Sonarr and Radarr are removed. They are not part of this setup. The paths below are the same inside every container that mounts `/data`.

## Paths

| What | Path inside the container | On the NAS |
| --- | --- | --- |
| Whole share | `/data` | `/volume1/data` |
| SABnzbd incomplete | `/data/usenet/incomplete-downloads` | `/volume1/data/usenet/incomplete-downloads` |
| SABnzbd completed | `/data/usenet/downloads` | `/volume1/data/usenet/downloads` |
| qBittorrent default save | `/data/torrents` | `/volume1/data/torrents` |
| qBittorrent movies category | `/data/torrents/movies` | `/volume1/data/torrents/movies` |
| qBittorrent TV category | `/data/torrents/tv` | `/volume1/data/torrents/tv` |
| Library (Plex and Bazarr) | `/data/media` | `/volume1/data/media` |

SABnzbd categories are relative to the completed folder. A category named `tv` is `/data/usenet/downloads/tv`, not a second mount.

Plex and Bazarr mount only `/volume1/data/media` at `/data/media`. They do not see the download trees.

## How the apps find each other

`NETWORK_MODE=bridge` is Docker's default bridge, not a Compose network. Containers on that bridge do not resolve each other's Compose service names. Sonarr and Radarr use the NAS LAN address and the published port:

| Download client | Host in Sonarr/Radarr | Port |
| --- | --- | --- |
| SABnzbd | `192.168.4.4` | 8775 |
| qBittorrent | `192.168.4.4` | 8090 |

## qBittorrent, so the import can see the file

In qBittorrent, set **Seeding Limits** → action to **Pause torrent** / **Stop torrent**. Do not set it to **Remove**. If the torrent is removed when it hits the ratio, the files can be gone before Sonarr or Radarr imports them.

Do not set a **Post-Import Category** in Sonarr or Radarr that moves the files. The import is a hardlink into the library. A category change that relocates the download breaks that.

## What this is

This is the [TRaSH single-share layout](https://trash-guides.info/File-and-Folder-Structure/): one `/data` mount, identical paths in the download clients and the arrs, no remote path mapping. It is the layout on the NAS, not a suggestion beside a different setup.

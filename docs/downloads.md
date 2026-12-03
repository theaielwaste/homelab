# Downloads and imports

Sonarr and Radarr import from SABnzbd and qBittorrent with Remote Path Mappings. That is the working setup on this NAS. The paths differ inside each container on purpose, and imports hardlink because the arrs mount the whole data share.

## One share

`DOCKERSTORAGEDIR` is `/volume1/data`. Library files and both download trees live on that share.

| App | Host path | Path inside the container |
| --- | --- | --- |
| Sonarr, Radarr, Unpackerr | `/volume1/data` | `/data` |
| SABnzbd completed | `/volume1/data/usenet/downloads` | `/downloads/usenet` |
| SABnzbd incomplete | `/volume1/data/usenet/incomplete-downloads` | `/incomplete-downloads` |
| qBittorrent | `/volume1/data/torrents` | `/downloads` |
| Plex, Bazarr | `/volume1/data/media` | `/data/media` |

## Remote path mappings

In Sonarr and Radarr, the download client host is the NAS LAN address (written here as `192.168.x.x`):

| Remote path (what the download client reports) | Local path (what the arr container sees) |
| --- | --- |
| `/downloads/usenet` | `/data/usenet/downloads` |
| `/downloads` | `/data/torrents` |

SABnzbd's completed folder is `/downloads/usenet` in its own container, which is `/volume1/data/usenet/downloads` on disk. The mapping tells Sonarr and Radarr to open that same directory at `/data/usenet/downloads`. qBittorrent's `/downloads` is `/volume1/data/torrents`, which the arrs open at `/data/torrents`.

Hardlinks work because the arr container has all of `/volume1/data` on one mount. The download directory and the library directory are the same filesystem, so Sonarr and Radarr can hardlink a completed file into the library instead of copying it.

## Optional alternative

[TRaSH Guides](https://trash-guides.info/File-and-Folder-Structure/) describe a tidier layout where the arrs and the download clients mount the same internal paths (`/data/torrents`, `/data/usenet`). Remote path mappings are unnecessary in that layout. This project does not use it. The mappings above are the ones in use. Switching would mean changing volume mounts and the paths already saved in each app, which is a migration, not a fix for a broken import.

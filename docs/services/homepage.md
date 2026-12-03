# Homepage

Dashboard for the stack. Image `ghcr.io/gethomepage/homepage:latest`, NAS port 3000 → container 3000.

## How it runs

Config is `/volume1/docker/appdata/homepage/config` → `/app/config`. The environment is `TZ` and `HOMEPAGE_ALLOWED_HOSTS`. This image does not use `PUID` or `PGID`, so those are not set.

`HOMEPAGE_ALLOWED_HOSTS` in git is the placeholder `192.168.x.x:3000,hp.example.com`. The NAS `.env` has the real LAN address and the real homepage hostname.

## Docker socket

The compose file mounts `/var/run/docker.sock` read-only so the dashboard can show container stats. Read-only stops a process in the container from starting or stopping containers through a writable socket. It does not hide the API. Anything that can open the socket can still list containers and read their details.

The tighter option is a socket proxy in the same project. linuxserver's `socket-proxy` (or `tecnativa/docker-socket-proxy`) mounts the socket, exposes only the read endpoints Homepage needs, and Homepage uses `DOCKER_HOST` to reach the proxy instead of the raw socket. That proxy is not in arr-compose yet. The committed mount is `:ro`, which is the change to mirror on the NAS now.

Keep the dashboard on the LAN or the tailnet. The allowed-hosts list is what Homepage will answer.

## Not in this repo

The widget API keys inside `/volume1/docker/appdata/homepage/config`.

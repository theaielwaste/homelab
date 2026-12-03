# Dozzle

Live logs for the Docker containers on the DS218+.

## Role

Dozzle tails container logs in a browser. It is the quick check when a media app or Pi-hole misbehaves, before opening an SSH session.

## Reachability

Template host port: `DOZZLE_PORT`, container port 8080. Keep this on the LAN or the tailnet. The template does not put it on Cloudflare Tunnel.

The template mounts `/var/run/docker.sock` read-only. That socket can inspect and, with a read-write mount, control the Docker daemon. Read-only is the template default. TODO: confirm the live container is mounted the same way, and whether Dozzle itself has a login. If the UI has no login, the DSM firewall and Tailscale ACLs are what keep it private.

## Template

Service `dozzle`. Suggested image: `amir20/dozzle:<tag>`. No config volume.

## Not in this repo

Nothing secret is required to start the template. Do not add a Dozzle user database to git if you turn authentication on later.

## TODO

- [ ] Image tag and host port
- [ ] Auth on the UI, or an explicit decision that the tailnet is enough

# Pi-hole

Not a service in Container Manager project arr-compose. The original overview lists it as network-wide DNS filtering. TODO: confirm it still runs as its own container, and which clients use it.

Network-wide DNS filtering, when it is running.

## Role

Clients that use Pi-hole as their resolver get ad and tracker blocking, plus any local DNS records configured on the NAS. Those records are not in git.

## Reachability

The arr-compose `.env` has no Pi-hole ports or password. TODO: host ports, if the container still exists. The admin UI belongs on the LAN or the tailnet.

TODO: which clients actually use it (LAN DHCP DNS, Tailscale split DNS, or both), and the admin URL you use from the tailnet.

## Template

Not defined in [`compose/docker-compose.yml`](../../compose/docker-compose.yml).

DSM can already listen on port 53. TODO: record how this NAS avoids that clash if Pi-hole is still bound to 53.

## Not in this repo

The web password, blocklists, upstream resolvers, and local DNS overrides.

## TODO

- [ ] Image tag
- [ ] Host paths and host ports from Container Manager
- [ ] Upstream resolvers
- [ ] Clients that point at Pi-hole
- [ ] Gravity update schedule, if it is not the image default

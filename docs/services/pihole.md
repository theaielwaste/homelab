# Pi-hole

Network-wide DNS filtering. Runs in Container Manager on the DS218+.

## Role

Clients that use Pi-hole as their resolver get ad and tracker blocking, plus any local DNS records configured on the NAS. Those records are not in git.

## Reachability

DNS and the admin UI are published on the NAS host ports in `.env` (`PIHOLE_DNS_PORT`, `PIHOLE_WEB_PORT`). That is for the LAN and, if you choose, the tailnet. The template does not put Pi-hole on the Cloudflare Tunnel.

TODO: which clients actually use it (LAN DHCP DNS, Tailscale split DNS, or both), and the admin URL you use from the tailnet.

## Template

Service `pihole`. Suggested image: `pihole/pihole:<tag>`.

The template sets both `WEBPASSWORD` and `FTLCONF_webserver_api_password` from `PIHOLE_WEBPASSWORD`, because Pi-hole v5 and v6 read different names. TODO: confirm which one this image uses, and drop the other if it causes a warning.

DSM can already listen on port 53. TODO: record how this NAS avoids that clash before publishing `PIHOLE_DNS_PORT=53`.

Volumes in the template:

- config → `/etc/pihole`
- dnsmasq config → `/etc/dnsmasq.d`

## Not in this repo

The web password, blocklists, upstream resolvers, and local DNS overrides.

## TODO

- [ ] Image tag
- [ ] Host paths and host ports from Container Manager
- [ ] Upstream resolvers
- [ ] Clients that point at Pi-hole
- [ ] Gravity update schedule, if it is not the image default

# cloudflared

Outbound connector for Cloudflare Tunnel. This is the secure remote ingress in front of HTTP names I choose to publish. The home router does not forward a port for it.

## Role

`cloudflared` dials Cloudflare. Cloudflare DNS routes a public name to the tunnel. The connector uses `CLOUDFLARE_TUNNEL_TOKEN`. With a token, the ingress rules stay in the Cloudflare dashboard, so hostnames are not stored in git.

## Reachability

The container has no published host port in the template. It only needs outbound HTTPS. TODO: list the hostnames and the internal service URL each one targets. Keep that list out of git if the names should stay unlisted.

## Template

Service `cloudflared` in [`compose/docker-compose.yml`](../../compose/docker-compose.yml). Suggested image: `cloudflare/cloudflared:<tag>` (TODO: the tag running in Container Manager).

## Not in this repo

The tunnel token, the Cloudflare account, Access policies, and the DNS zone file.

## TODO

- [ ] Image tag from Container Manager
- [ ] Tunnel name
- [ ] Published hostnames and their origins
- [ ] Whether theaielwaste.io is one of those hostnames or is hosted somewhere else

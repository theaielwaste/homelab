# cloudflared

Not a service in Container Manager project arr-compose. The original overview lists it as the outbound Cloudflare Tunnel connector, and [../networking.md](../networking.md) still describes that path. There is no `cloudflared` service and no tunnel token in this project's compose file or `.env.example`. TODO: confirm the connector still runs somewhere else on the NAS.

Outbound connector for Cloudflare Tunnel, when it is running. The home router does not forward a port for it.

## Role

`cloudflared` dials Cloudflare. Cloudflare DNS routes a public name to the tunnel. A token-based connector keeps ingress rules in the Cloudflare dashboard. That token is not in arr-compose's `.env`.

## Reachability

A tunnel connector only needs outbound HTTPS. TODO: list the hostnames and the internal URL each one targets, if they should be public at all. Examples used in this repo are `plex.example.com` and `hp.example.com`.

## Template

Not defined in [`compose/docker-compose.yml`](../../compose/docker-compose.yml). TODO: image tag, if the container still exists outside arr-compose.

## Not in this repo

The tunnel token, the Cloudflare account, Access policies, and the DNS zone file.

## TODO

- [ ] Image tag from Container Manager
- [ ] Tunnel name
- [ ] Published hostnames and their origins
- [ ] Whether theaielwaste.io is one of those hostnames or is hosted somewhere else

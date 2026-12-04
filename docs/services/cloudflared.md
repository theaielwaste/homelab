# cloudflared

Not a service in Container Manager project arr-compose. The original overview lists it as the outbound Cloudflare Tunnel connector, and [../networking.md](../networking.md) still describes that path. There is no `cloudflared` service and no tunnel token in this project's compose file or `.env.example`. The `cloudflared` container still runs on the NAS outside arr-compose (`cloudflare/cloudflared:latest` was running on 3 December 2026).

Outbound connector for Cloudflare Tunnel. The home router does not forward a port for it.

## Role

`cloudflared` dials Cloudflare. Cloudflare DNS routes a public name to the tunnel. A token-based connector keeps ingress rules in the Cloudflare dashboard. That token is not in arr-compose's `.env`.

## Reachability

A tunnel connector only needs outbound HTTPS. Hostnames stay in the Cloudflare dashboard. Two that are recorded here:

- `clips.theaielwaste.io` → custfromhell-clips (nginx on NAS port 8099)
- `clips-up.theaielwaste.io` → custfromhell-upload (WebDAV on NAS port 8098)

See [custfromhell-clips.md](custfromhell-clips.md). Other public names, if any, are not listed yet.

## Template

Not defined in [`compose/docker-compose.yml`](../../compose/docker-compose.yml). Image `cloudflare/cloudflared:latest`.

## Not in this repo

The tunnel token, the Cloudflare account, Access policies, and the DNS zone file.

## TODO

- [ ] Tunnel name
- [ ] Any other published hostnames and their origins
- [ ] Whether theaielwaste.io is one of those hostnames or is hosted somewhere else

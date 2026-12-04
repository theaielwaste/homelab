# cloudflared

Not a service in Container Manager project arr-compose. It runs as its own Compose project at `/volume1/docker/cloudflared` (`compose.yaml`). Image `cloudflare/cloudflared:latest`. The container was running on 4 December 2026.

Outbound connector for Cloudflare Tunnel. The home router does not forward a port for it.

## Role

`cloudflared` dials Cloudflare. Cloudflare DNS routes a public name to the tunnel. A token-based connector keeps ingress rules in the Cloudflare dashboard. That token is not in arr-compose's `.env`, and it is not in this repo.

## How it runs

| | |
| --- | --- |
| Image | `cloudflare/cloudflared:latest` |
| Restart | `always` |
| Network | `bridge` |
| User | `65532:65532` (the image's non-root user) |
| Ports | none published |
| Config bind | `/volume1/docker/cloudflared/config.json` → `/etc/cloudflared/config.json` |
| Env | `TZ` America/Chicago, `NO_AUTOUPDATE=true`. The compose file also sets `PUID` 1030 and `PGID` 65356; this image does not use those as a process user. |

json-file log caps are `max-file: 10`, `max-size: 200k`. It is not opted in to Watchtower.

## Reachability

A tunnel connector only needs outbound HTTPS. Hostnames stay in the Cloudflare dashboard. Two that are recorded here:

- `clips.theaielwaste.io` → custfromhell-clips (nginx on NAS port 8099)
- `clips-up.theaielwaste.io` → custfromhell-upload (WebDAV on NAS port 8098)

See [custfromhell-clips.md](custfromhell-clips.md). Other public names, if any, are not listed yet.

## Not in this repo

The tunnel token (it is passed on the container command on the NAS), the Cloudflare account, Access policies, and the DNS zone file. Do not commit `compose.yaml` from the NAS as-is, `cert.pem`, or `config.json`.

## TODO

- [ ] Tunnel name
- [ ] Any other published hostnames and their origins
- [ ] Whether theaielwaste.io is one of those hostnames or is hosted somewhere else

# custfromhell-clips

Not a service in Container Manager project arr-compose. This is its own Compose project at `/volume1/docker/custfromhell-clips` on the NAS. It serves short-term Customers From Hell clip files and accepts uploads into the same directory.

Two containers, one data directory: `/volume1/data/custfromhell-temp`.

Both containers run as uid 1027, gid 65536 (`dockerlimited:dockergroup`).

## clips (HTTP)

Read-only nginx in front of the clip files. Image `nginxinc/nginx-unprivileged:alpine` (1.31.7-alpine was running on 3 December 2026).

| | |
| --- | --- |
| Image | `nginxinc/nginx-unprivileged:alpine` |
| Restart | `unless-stopped` |
| User | `1027:65536` |
| NAS port | 8099 → container 8080 |
| Files | `/volume1/data/custfromhell-temp` → `/usr/share/nginx/html:ro` |
| Config | `/volume1/docker/custfromhell-clips/default.conf` → `/etc/nginx/conf.d/default.conf:ro` |

Public name: [clips.theaielwaste.io](https://clips.theaielwaste.io), through Cloudflare Tunnel. [cloudflared.md](cloudflared.md).

`default.conf` listens on 8080, hides server tokens, turns autoindex off, returns 404 for `/`, and allows only GET and HEAD. Responses are `Cache-Control: no-store` and support byte ranges.

## upload (WebDAV)

Write path for the same directory. Image `hacdias/webdav:latest` (v5.18.0 was running on 3 December 2026).

| | |
| --- | --- |
| Image | `hacdias/webdav:latest` |
| Restart | `unless-stopped` |
| User | `1027:65536` |
| NAS port | 8098 → container 6060 |
| Files | `/volume1/data/custfromhell-temp` → `/data` |
| Config | `/volume1/docker/custfromhell-clips/webdav.yml` → `/config.yml:ro` |
| Command | `["-c", "/config.yml"]` |

Public name: [clips-up.theaielwaste.io](https://clips-up.theaielwaste.io), through Cloudflare Tunnel.

The image's built-in healthcheck probes port 6065. This server listens on 6060, so that check failed with "connection refused." The compose file replaces it with a check that expects HTTP 401 from `http://127.0.0.1:6060/`, which is what an unauthenticated probe gets when the server is up:

```yaml
healthcheck:
  test: ["CMD-SHELL", "wget -q --spider http://127.0.0.1:6060/ 2>&1 | grep -q 401"]
  interval: 30s
  timeout: 5s
  retries: 3
  start_period: 10s
```

## Compose on the NAS

`/volume1/docker/custfromhell-clips/compose.yaml`, as it ran on 3 December 2026:

```yaml
services:
  clips:
    image: nginxinc/nginx-unprivileged:alpine
    container_name: custfromhell-clips
    restart: unless-stopped
    user: "1027:65536"
    ports:
      - "8099:8080"
    volumes:
      - /volume1/data/custfromhell-temp:/usr/share/nginx/html:ro
      - /volume1/docker/custfromhell-clips/default.conf:/etc/nginx/conf.d/default.conf:ro
  upload:
    image: hacdias/webdav:latest
    container_name: custfromhell-upload
    restart: unless-stopped
    user: "1027:65536"
    ports:
      - "8098:6060"
    volumes:
      - /volume1/data/custfromhell-temp:/data
      - /volume1/docker/custfromhell-clips/webdav.yml:/config.yml:ro
    command: ["-c", "/config.yml"]
    healthcheck:
      test: ["CMD-SHELL", "wget -q --spider http://127.0.0.1:6060/ 2>&1 | grep -q 401"]
      interval: 30s
      timeout: 5s
      retries: 3
      start_period: 10s
```

`default.conf` is next to that file. A backup of the compose file from before the healthcheck change is also there as `compose.yaml.bak-20261203-2224`. Leave the backup on the NAS; it does not belong in git.

## Not in this repo

`webdav.yml` holds the WebDAV credentials. It stays on the NAS and is not committed. The Cloudflare tunnel token and Access policies are also out of git.

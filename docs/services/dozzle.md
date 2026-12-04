# Dozzle

Live container logs in a browser. It is a service in arr-compose. Image `amir20/dozzle:latest` (v11.6.0 was running on 3 December 2026).

| | |
| --- | --- |
| Image | `amir20/dozzle:latest` |
| Restart | `unless-stopped` |
| Network | `${NETWORK_MODE}` (`bridge`) |
| NAS port | 8892 → container 8080 |
| Data | `/volume1/docker/appdata/dozzle/data` → `/data` |
| Socket | `/var/run/docker.sock` → `/var/run/docker.sock:ro` |
| Env | `DOZZLE_LEVEL=info`, `DOZZLE_AUTH_PROVIDER=none`, `DOZZLE_ENABLE_ACTIONS=false` |

The UI is on the LAN at `http://192.168.4.4:8892`. It is not published through Cloudflare Tunnel. json-file log limits match the rest of the project. Dozzle is opted in to Watchtower. [watchtower.md](watchtower.md). TODO: how it is reached off the LAN, if it still is.

`DOZZLE_TAILSIZE` is not set. Dozzle v11 no longer uses it.

## Auth and actions

Auth is off on purpose. The UI stays on the LAN, so a Dozzle login is not required. Do not put port 8892 on a public hostname while auth is none.

Forward-proxy auth was tried first and failed. Dozzle v11 then logged "Unable to find remote user" and the UI showed "unauthorized user" in the corner of a black screen, because it expected `Remote-User` / `Remote-Email` headers that nothing in front of it was sending. Setting `DOZZLE_AUTH_PROVIDER` to `none` fixed that.

Actions and shell are off (`DOZZLE_ENABLE_ACTIONS=false`). The setup page should show both disabled.

A leftover `dozzle.yml` in the data directory may still say `authProvider: forward-proxy`. The running container is driven by the compose environment, which is `none`.

## Not in this repo

Nothing secret is required to start the service. The data directory on the NAS can hold `users.yml` and related files. Leave those out of git if you turn authentication on later.

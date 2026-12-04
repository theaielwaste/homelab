# OpenCode

Not a service in Container Manager project arr-compose. It runs as its own Compose project at `/volume1/docker/opencode` (`compose.yaml`). Image `ghcr.io/anomalyco/opencode:latest`.

A self-hosted OpenCode server, bound to all interfaces inside the container.

## How it runs

| | |
| --- | --- |
| Image | `ghcr.io/anomalyco/opencode:latest` |
| Restart | `unless-stopped` |
| Network | Compose project network `opencode_default` |
| NAS port | 4096 → container 4096 |
| Command | `serve --hostname 0.0.0.0 --port 4096` |
| Timezone | `America/Chicago` |
| Workspace | `/volume1/projects` → `/workspace` |
| Data | `/volume1/docker/opencode/data` → `/root/.local/share/opencode` |
| Config | `/volume1/docker/opencode/config` → `/root/.config/opencode` |

It is not opted in to Watchtower. [watchtower.md](watchtower.md).

## Reachability

On the LAN at port 4096. No Cloudflare Tunnel hostname is recorded for it. Do not put this port on a public hostname. TODO: access from outside the LAN.

## Not in this repo

The UI password and LLM provider API keys. On 4 December 2026 those values were still written directly in the NAS compose file. They must not be copied into git. Move them into a gitignored `.env` (or the OpenCode config on the NAS) and rotate anything that has been in that compose file.

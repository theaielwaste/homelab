# dockerproxy

Read-only Docker socket proxy for Homepage. Image `lscr.io/linuxserver/socket-proxy:latest` (3.4.9-r0-ls109 was running on 4 December 2026).

| Setting | Value |
| --- | --- |
| `CONTAINERS` | `1` (list containers and their status) |
| `INFO` | `1` |
| `POST` | `0` (block write actions) |
| Socket | `/var/run/docker.sock` mounted `:ro` |
| Root filesystem | `read_only: true`, with `tmpfs` on `/run` |
| Ports | none |

Homepage is the only app that talks to it. Homepage's `docker.yaml` is:

```yaml
my-docker:
  host: dockerproxy
  port: 2375
```

That file lives in `/volume1/docker/appdata/homepage` on the NAS. It is not committed here.

The copy of the compose file in this repo does not set `network_mode` on dockerproxy or Homepage. They join the Compose project network, so the name `dockerproxy` resolves. The arr apps are on the default bridge instead, and they reach each other at `192.168.4.4` plus a published port. They do not use this name. See [../downloads.md](../downloads.md).

On 4 December 2026 the live NAS compose set `network_mode: ${NETWORK_MODE}` (`bridge`) on dockerproxy, Homepage, and Watchtower. dockerproxy still published no host port. That is a difference to fix on the NAS, or Homepage's Docker widgets will not resolve `dockerproxy`. [../../compose/README.md](../../compose/README.md).

The container is opted in to Watchtower. json-file log limits match the other services.

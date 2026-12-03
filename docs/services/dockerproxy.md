# dockerproxy

Read-only Docker socket proxy for Homepage. Image `lscr.io/linuxserver/socket-proxy:latest`.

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

dockerproxy and Homepage do not set `network_mode`. They join the Compose project network, so the name `dockerproxy` resolves. The arr apps are on the default bridge instead, and they reach each other at `192.168.4.4` plus a published port. They do not use this name. See [../downloads.md](../downloads.md).

The container is opted in to Watchtower. json-file log limits match the other services.

# Homepage

Dashboard. Image `ghcr.io/gethomepage/homepage:latest` (v2.9.1 was running on 4 December 2026). NAS port 3000.

| | |
| --- | --- |
| Config | `/volume1/docker/appdata/homepage` → `/app/config` |
| Env in this repo | `PUID` 1027, `PGID` 65536, `HOMEPAGE_ALLOWED_HOSTS` |
| Allowed hosts (intended) | `192.168.4.4:3000` |
| Depends on | `dockerproxy` |

Homepage does not mount the Docker socket. Stats come from dockerproxy. In the config directory on the NAS, `docker.yaml` is:

```yaml
my-docker:
  host: dockerproxy
  port: 2375
```

`host: dockerproxy` works only when Homepage and dockerproxy are on the Compose project network. The copy of the compose file in this repo leaves `network_mode` unset on those two services for that reason. The media apps are on the default bridge and are not reached by that name. [dockerproxy.md](dockerproxy.md), [../downloads.md](../downloads.md), [../../compose/README.md](../../compose/README.md).

On 4 December 2026 the live NAS compose set `network_mode: ${NETWORK_MODE}` (`bridge`) on both Homepage and dockerproxy, and the running Homepage container did not have `HOMEPAGE_ALLOWED_HOSTS` set. `docker.yaml` still pointed at `dockerproxy:2375`. That hostname will not resolve on the default bridge. This file describes the intended layout in git, not that live mismatch.

Homepage is opted in to Watchtower. json-file log limits match the other services.

## Not in this repo

Widget API keys inside `/volume1/docker/appdata/homepage`.

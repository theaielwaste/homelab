# Homepage

Dashboard. Image `ghcr.io/gethomepage/homepage:latest`. NAS port 3000.

| | |
| --- | --- |
| Config | `/volume1/docker/appdata/homepage` → `/app/config` |
| Env | `PUID` 1027, `PGID` 65536, `HOMEPAGE_ALLOWED_HOSTS` |
| Allowed hosts | `192.168.4.4:3000` |
| Depends on | `dockerproxy` |

Homepage does not mount the Docker socket. Stats come from dockerproxy. In the config directory on the NAS, `docker.yaml` is:

```yaml
my-docker:
  host: dockerproxy
  port: 2375
```

`host: dockerproxy` works because Homepage and dockerproxy are on the Compose project network. The media apps are on the default bridge and are not reached by that name. [dockerproxy.md](dockerproxy.md), [../downloads.md](../downloads.md).

Homepage is opted in to Watchtower. json-file log limits match the other services.

## Not in this repo

Widget API keys inside `/volume1/docker/appdata/homepage`.

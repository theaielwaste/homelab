# Deploy

Container Manager on the DS218+ is where this stack runs. [`compose/docker-compose.yml`](../compose/docker-compose.yml) is a template you can validate and, once `.env` matches the NAS, use to recreate the project. Cloning the repo does not start containers and does not change DSM.

## Before you start

- You can reach DSM over the LAN or Tailscale. Do not port-forward the router to get there.
- Container Manager is installed. TODO: the Container Manager version on this NAS, and whether the CLI is `docker compose` or `docker-compose`.
- A DSM user whose uid/gid will own config files. Look up `PUID` and `PGID` with `id <user>`.
- Host paths for config, media, and downloads. Create the directories in File Station before the first start so Docker does not create them as root.

## Configure

On the NAS, outside git or in a clone you will not push:

```bash
cp .env.example .env
# edit .env and fill every blank from Container Manager and File Station
chmod 600 .env
```

`.env` is gitignored. Check with `git check-ignore -v .env` before any commit.

From `compose/`:

```bash
docker compose config
```

Read the output. Confirm image tags, host paths, and host ports. `docker compose config` prints secret values from `.env` to the terminal. Run it somewhere that output is not logged into a ticket or a screenshot you plan to publish.

Fix anything that does not match the live project before starting containers. In particular:

- Volume targets assume the suggested images in `.env.example`. Another image may use different paths inside the container.
- Pi-hole publishes DNS on the host port in `PIHOLE_DNS_PORT`. DSM can already be bound to port 53. TODO: record how this NAS avoids that clash.
- Dozzle mounts `/var/run/docker.sock` read-only. That socket is the Docker API. Keep Dozzle on the tailnet or LAN, and TODO whether its UI has its own login.
- `PLEX_CLAIM` is only needed while claiming the server. Clear it afterwards.

## Start

Either create a project in Container Manager from this Compose file, or over SSH:

```bash
cd compose
docker compose up -d
docker compose ps
```

If a project named `homelab` already exists, point this file at that project or deploy under the existing name. Starting a second project with the same container names will fail, which is safer than running two Plex servers by accident.

Watch logs with Dozzle once it is up, or:

```bash
docker compose logs -f --tail=100
```

## Stop and roll back

```bash
docker compose stop
```

`stop` keeps containers and the files under the host paths in `.env`.

```bash
docker compose down
```

`down` removes containers and the template's `homelab` network. It does not remove bind-mounted config or media. Do not add `-v` unless you intend to drop named volumes. This template uses bind mounts, so `-v` still would not delete those host paths, but it is a bad habit next to a media library.

To return to the previous Container Manager project, stop this one and start the project you exported from. TODO: keep a copy of the last known-good Compose file from Container Manager in a private place before the first deploy from this repo.

## What this template does not do

- It does not open router ports.
- It does not join Tailscale. The NAS joins the tailnet from the DSM Tailscale package.
- It does not install the SSH hardening settings. That is [ssh-hardening-dsm7.md](ssh-hardening-dsm7.md).
- It does not schedule backups. That is [backups.md](backups.md).

# Deploy

Container Manager project **arr-compose** is this stack. [`compose/docker-compose.yml`](../compose/docker-compose.yml) matches that project, plus the edits in [../compose/README.md](../compose/README.md). Cloning the repo does not start containers and does not change DSM.

## Before you start

- You can reach DSM on the LAN. TODO: remote admin path. Do not port-forward the router to get there.
- Container Manager is already hosting `arr-compose`. TODO: the Container Manager version, and whether the CLI on this DSM is `docker compose` or `docker-compose`.
- Files are owned by uid **1027** and gid **65536** (`PUID` / `PGID` in `.env`).
- Config directories live under `/volume1/docker/appdata/<service>`. The data share is `/volume1/data`. Create a missing config directory before the first start of a new service so Docker does not create it as root.

## Configure

On the NAS, in the project directory, outside any clone you will push:

```bash
cp .env.example .env
chmod 600 .env
```

`HOMEPAGE_ALLOWED_HOSTS` is already `192.168.4.4:3550`. Set `PLEX_CLAIM_TOKEN` only while claiming the server, then clear it. `PLEX_VERSION` stays `docker`. Leave the paths, ids, timezone, and log limits as they are.

`.env` is gitignored. Check with `git check-ignore -v .env` before any commit.

From `compose/` in a clone:

```bash
docker compose --env-file ../.env config
```

`docker compose config` prints `PLEX_CLAIM_TOKEN` if it is set. Do not paste that output into a ticket or a screenshot.

The committed file is the live project, including Watchtower, dockerproxy, the single `/data` mounts, and json-file log limits on every service. Read [../compose/README.md](../compose/README.md) before replacing the project in Container Manager.

## Start

Update the existing **arr-compose** project from this file. Starting a second project that reuses container names (`plex`, `sonarr`, and the rest) will fail, which is safer than two Plex servers.

Over SSH, from the project directory that holds both files:

```bash
docker compose up -d
docker compose ps
```

Logs:

```bash
docker compose logs -f --tail=100
```

## Stop and roll back

```bash
docker compose stop
```

`stop` keeps containers and every bind-mounted directory under `/volume1/docker/appdata` and `/volume1/data`.

```bash
docker compose down
```

`down` removes the containers. Services use `network_mode` (`bridge` or, for Plex, `host`), so this does not delete a custom network or any host path. Do not add `-v` next to the media share.

Keep the previous compose file from Container Manager until the edited project has been started once and the Plex and Homepage checks in [../compose/README.md](../compose/README.md) look right.

## What deploying this file does not do

- It does not open router ports.
- It does not install Tailscale. This NAS used to join a tailnet from the DSM Tailscale package. It does not now.
- It does not install the SSH hardening settings. That is [ssh-hardening-dsm7.md](ssh-hardening-dsm7.md).
- It does not schedule backups. That is [backups.md](backups.md).
- It does not load `tun.ko`. That boot task is documented in [networking.md](networking.md) for a VPN container this project does not run.

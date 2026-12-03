# Dozzle

Not a service in Container Manager project arr-compose. The original overview lists it for live container logs. TODO: confirm it still runs outside that project. Log caps for the arr-compose services are the json-file limits in `.env` (`DOCKERLOGGING_MAXFILE`, `DOCKERLOGGING_MAXSIZE`).

Live logs for Docker containers, when Dozzle is running.

## Role

Dozzle tails container logs in a browser. It is the quick check when a media app or Pi-hole misbehaves, before opening an SSH session.

## Reachability

Not defined in [`compose/docker-compose.yml`](../../compose/docker-compose.yml). Homepage reads the Docker API through [dockerproxy](dockerproxy.md). Watchtower mounts the socket read-write so it can recreate containers. See [watchtower.md](watchtower.md).

## Template

TODO: image tag and host port, if Dozzle is still installed.

## Not in this repo

Nothing secret is required to start the template. Do not add a Dozzle user database to git if you turn authentication on later.

## TODO

- [ ] Image tag and host port
- [ ] Auth on the UI, or an explicit decision that the tailnet is enough

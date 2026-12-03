# Compose template

[`docker-compose.yml`](docker-compose.yml) is a sanitized template for the containers already listed in this repo. Container Manager on the DS218+ is the source of truth for what is running. This file was not exported from the NAS.

Before any deploy:

1. Copy [`../.env.example`](../.env.example) to `.env` on the NAS (that file is gitignored).
2. Set every blank variable. Image comments in `.env.example` are suggestions. Use the image and tag Container Manager shows.
3. Volume targets (`/config`, `/data`, `/downloads`, Pi-hole's `/etc/pihole`) match the suggested images. If the live container uses another image, change the target before starting it.
4. Host ports are published on the NAS so tailnet and LAN clients can reach a service. They are not router forwards. See [../docs/networking.md](../docs/networking.md).
5. Validate with `docker compose config` from this directory. Deploy steps are in [../docs/deploy.md](../docs/deploy.md).

`cloudflared` uses a token (`TUNNEL_TOKEN`) and keeps ingress rules in Cloudflare. Do not add a tunnel credentials JSON file to the repo.

`restart: unless-stopped` is the template policy. TODO: confirm it matches each container in Container Manager.

The Compose project name is `homelab`. TODO: confirm the project name already used on the NAS before a deploy, so this template does not create a second copy of the stack.

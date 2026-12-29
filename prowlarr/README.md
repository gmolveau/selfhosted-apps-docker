# Prowlarr

[Prowlarr](https://prowlarr.com/) manages torrent and Usenet indexers and synchronizes
them with the *arr applications. The container image is published by
[home-operations](https://github.com/home-operations/containers/pkgs/container/prowlarr).

This Compose stack also runs FlareSolverr for indexers protected by Cloudflare.
Both Prowlarr and FlareSolverr share Gluetun's network namespace, so their outbound
traffic and DNS go through the VPN.

## Configuration

Set `ROOT_DOMAIN`, `PUID`, and `PGID` in the root `.env` (see `../example.env`). This
service does not use a service-specific `.env` file; configure Gluetun separately in
`gluetun/.env`.

- Configuration: `./volumes/config` is mounted at `/config`.
- Blackhole: `./volumes/blackhole` is mounted at `/blackhole`.

Ensure these host directories are writable by `PUID:PGID`.

## Start

From the repository root:

```bash
just up-one prowlarr
```

Start Traefik and Gluetun first. Both services share Gluetun's network namespace, so
recreate them after recreating Gluetun. Running `just up` handles the startup order
automatically.

The WebUI is available at `https://prowlarr.${ROOT_DOMAIN}`. FlareSolverr is internal
to the stack and does not have a public Traefik route.

## Internal connections

Prowlarr, FlareSolverr, and the other media apps share one network namespace. Use
`http://127.0.0.1:8191` for FlareSolverr. Connections to sibling *arr apps similarly
use loopback: Sonarr `8989`, Radarr `7878`, and Lidarr `8686`.

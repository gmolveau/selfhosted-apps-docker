# Prowlarr

[Prowlarr](https://prowlarr.com/) manages torrent and Usenet indexers and synchronizes
them with the *arr applications. The container image is published by
[home-operations](https://github.com/home-operations/containers/pkgs/container/prowlarr).

This Compose stack also runs FlareSolverr for indexers protected by Cloudflare.
Both Prowlarr and FlareSolverr route their outbound HTTP traffic through Gluetun's
proxy at `gluetun:8888`.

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

Start Traefik and Gluetun first so the external `proxy`, `arr`, and `vpn` networks
exist and the VPN proxy is available. Running `just up` handles the startup order
automatically.

The WebUI is available at `https://prowlarr.${ROOT_DOMAIN}`. FlareSolverr is internal
to the stack and does not have a public Traefik route.

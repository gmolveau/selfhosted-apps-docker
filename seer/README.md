# Seerr

[Seerr](https://github.com/seerr-team/seerr) provides media discovery and request
management for Jellyfin and the *arr stack. The directory and Compose service are named
`seer`, and the container image is published as `ghcr.io/seerr-team/seerr`.

## Configuration

Set `ROOT_DOMAIN`, `PUID`, and `PGID` in the root `.env` (see `../example.env`). This
service does not use a service-specific `.env` file.

Configuration is stored in `./volumes/config`, mounted at `/app/config`. Ensure this
directory is writable by `PUID:PGID`.

## Start

From the repository root:

```bash
just up-one seer
```

Start Traefik and Gluetun first. Traefik creates `traefik-seer`; Gluetun creates
`seer-arr`. Seerr keeps its own network namespace and reaches the *arr apps through
Gluetun's aliases on `seer-arr`. Continue to use names such as `sonarr:8989`,
`radarr:7878`, and `lidarr:8686`, not loopback.

Seerr also creates the internal `seer-jellyfin` network for its Jellyfin connection.
Jellyfin joins that network externally and starts afterward. Running `just up` handles
the startup and shutdown order automatically.

The WebUI is available at `https://seer.${ROOT_DOMAIN}`. Connect Seerr to Jellyfin and
your *arr applications through its settings pages.

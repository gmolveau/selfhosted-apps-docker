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

Start Traefik and Gluetun first so the external `proxy` and `arr` networks exist.
Running `just up` handles the startup order automatically.

The WebUI is available at `https://seer.${ROOT_DOMAIN}`. Connect Seerr to Jellyfin and
your *arr applications through its settings pages.

# Lidarr

[Lidarr](https://lidarr.audio/) monitors and downloads music. The container image is
published by [home-operations](https://github.com/home-operations/containers/pkgs/container/lidarr).

## Configuration

Set `ROOT_DOMAIN`, `PUID`, and `PGID` in the root `.env` (see `../example.env`). This
service does not use a service-specific `.env` file.

- Configuration: `./volumes/config` is mounted at `/config`.
- Media and downloads: `~/files` is mounted at `/data`.

Ensure these host directories are writable by `PUID:PGID`.

## Start

From the repository root:

```bash
just up-one lidarr
```

Start Traefik and Gluetun first. This service shares Gluetun's network namespace, so
recreate it after recreating Gluetun. Running `just up` handles the startup order
automatically.

The WebUI is available at `https://lidarr.${ROOT_DOMAIN}`. To use qBittorrent as a
download client, use host `127.0.0.1`, port `8080`, and a save path under `/data`,
such as `/data/downloads`. Lidarr and qBittorrent share the same network namespace.

# Bazarr

[Bazarr](https://www.bazarr.media/) downloads and manages subtitles for media managed
by Sonarr and Radarr. The container image is published by
[home-operations](https://github.com/home-operations/containers/pkgs/container/bazarr).

## Configuration

Set `ROOT_DOMAIN`, `PUID`, and `PGID` in the root `.env` (see `../example.env`). This
service does not use a service-specific `.env` file.

- Configuration: `./volumes/config` is mounted at `/config`.
- Media: `~/files` is mounted at `/data`.

Ensure these host directories are writable by `PUID:PGID`.

## Start

From the repository root:

```bash
just up-one bazarr
```

Start Traefik and Gluetun first. This service shares Gluetun's network namespace, so
recreate it after recreating Gluetun. Running `just up` handles the startup order
automatically.

The WebUI is available at `https://bazarr.${ROOT_DOMAIN}`. Since all three apps share
one network namespace, connect Bazarr to Sonarr at `http://127.0.0.1:8989` and Radarr
at `http://127.0.0.1:7878`, using the same `/data` paths as those applications.

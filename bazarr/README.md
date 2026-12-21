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

Start Traefik and Gluetun first so the external `proxy` and `arr` networks exist.
Running `just up` handles the startup order automatically.

The WebUI is available at `https://bazarr.${ROOT_DOMAIN}`. Connect Bazarr to Sonarr
and Radarr in its settings, using the same `/data` paths as those applications.

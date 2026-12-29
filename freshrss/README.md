# FreshRSS

[FreshRSS](https://github.com/FreshRSS/FreshRSS) is a self-hosted RSS feed reader. This
stack uses the [LinuxServer.io image](https://github.com/linuxserver/docker-freshrss).

## Configuration

Set `ROOT_DOMAIN`, `PUID`, and `PGID` in the root `.env` (see `../example.env`). This
service does not use a service-specific `.env` file.

Configuration is stored in `./volumes/config`, mounted at `/config`. Ensure this
directory is writable by `PUID:PGID`. Feeds are refreshed by the container's cron job
every 10 minutes.

## Start

Start Traefik first to create the external `traefik-freshrss` network. Then, from the
repository root:

```bash
just up-one freshrss
```

The WebUI is available at `https://freshrss.${ROOT_DOMAIN}`. Complete the FreshRSS
installation and create your user through the WebUI. Running `just up` handles the
startup order automatically.

## Fever API

The Fever-compatible API can be enabled in FreshRSS; see the
[Fever API documentation](https://freshrss.github.io/FreshRSS/en/users/06_Fever_API.html).

## Readers

- macOS: Reeder
- iOS: Reeder
- Linux: NewsFlash
- Web: the FreshRSS WebUI

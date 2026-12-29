# Stirling PDF

[Stirling PDF](https://github.com/Stirling-Tools/Stirling-PDF) is a locally hosted web
application for viewing and manipulating PDF files.

## Configuration

From this directory, create the service environment file:

```bash
cp example.env .env
```

Set `SECURITY_INITIALLOGIN_USERNAME` and `SECURITY_INITIALLOGIN_PASSWORD` in `.env`.
Also set `ROOT_DOMAIN`, `PUID`, and `PGID` in the root `.env` (see `../example.env`).

- Configuration: `./volumes/configs` is mounted at `/configs`.
- Working storage: `./volumes/storage` is mounted at `/storage`.

Ensure both directories are writable by `PUID:PGID`.

## Start

Start Traefik first to create the external `traefik-stirling-pdf` network. Then, from
the repository root:

```bash
just up-one stirling-pdf
```

The WebUI is available at `https://pdf.${ROOT_DOMAIN}`. Running `just up` handles the
startup order automatically.

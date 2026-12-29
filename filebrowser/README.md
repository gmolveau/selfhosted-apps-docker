# Filebrowser

[Filebrowser](https://filebrowser.org/) provides a WebUI for managing files. See the
[installation documentation](https://filebrowser.org/installation) for application
details.

## Configuration

Set `ROOT_DOMAIN`, `PUID`, and `PGID` in the root `.env` (see `../example.env`). This
service does not use a service-specific `.env` file.

- Files: `~/files` is mounted at `/srv`.
- Database: `./volumes/database` is mounted at `/database`.

Ensure `~/files` exists and that both locations are writable by `PUID:PGID`.

## Start

Start Traefik first to create the external `traefik-filebrowser` network. Then, from
the repository root:

```bash
just up-one filebrowser
```

The WebUI is available at `https://filebrowser.${ROOT_DOMAIN}`. Change the initial
administrator username and password immediately after the first login under **Settings
→ Users**. Running `just up` handles the startup order automatically.

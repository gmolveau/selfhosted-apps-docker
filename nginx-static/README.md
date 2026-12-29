# Static files server with Basic Auth

This service publishes `~/files` through an unprivileged Nginx container. The files are
mounted read-only, directory indexing is enabled, and every request requires Basic
Auth. No custom image build is required.

## Configuration

Set `ROOT_DOMAIN`, `PUID`, and `PGID` in the root `.env` (see `../example.env`). Create
the password file from the repository root before starting the service:

```bash
htpasswd -Bc nginx-static/.htpasswd USERNAME
```

The command prompts for the password without putting it in shell history or the
container environment. Omit `-c` when adding or updating users in an existing file.
The host needs Apache's `htpasswd` utility.

`.htpasswd` is gitignored and mounted read-only into the container. Ensure it is
readable by the configured `PUID`, and ensure `~/files` exists.

## Start

Start Traefik first to create the external `traefik-nginx-static` network. Then, from
the repository root:

```bash
just up-one nginx-static
```

The server is available at `https://files.${ROOT_DOMAIN}`. Running `just up` handles
the startup order automatically.

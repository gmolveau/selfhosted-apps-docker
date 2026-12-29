# Wallabag

[Wallabag](https://wallabag.org/) is a read-it-later application. See the
[Docker image documentation](https://github.com/wallabag/docker) and
[administrator documentation](https://doc.wallabag.org/admin/console_commands/) for
application details.

## Configuration

From this directory, create the service environment file:

```bash
cp example.env .env
```

Set `SYMFONY__ENV__FROM_EMAIL` in `.env` and `ROOT_DOMAIN` in the root `.env` (see
`../example.env`). Wallabag's public URL is derived from `ROOT_DOMAIN` automatically.

- Images: `./volumes/wallabag_images` is mounted at `/var/www/wallabag/web/assets/images`.
- Data: `./volumes/wallabag_data` is mounted at `/var/www/wallabag/data`.

Ensure both directories are writable by Wallabag's internal web user.

## Start

Start Traefik first to create the external `traefik-wallabag` network. Then, from the
repository root:

```bash
just up-one wallabag
```

The WebUI is available at `https://wallabag.${ROOT_DOMAIN}`. The initial administrator
account is `wallabag` with password `wallabag`: create your own administrator account
and deactivate this default account. Running `just up` handles the startup order
automatically.

## Migrations

Open a shell in the running container and run pending migrations:

```bash
docker exec -it wallabag /bin/sh
./bin/console doctrine:migrations:migrate --env=prod
```

Always use `--env=prod`; otherwise Symfony may report that the `FrameworkBundle`
routing configuration cannot be found.

## Troubleshooting

### Permission errors

If Wallabag cannot create article images or other data files, check the ownership and
permissions of `volumes/wallabag_images` and `volumes/wallabag_data` on the host. The
internal web user must be able to write to both mounts.

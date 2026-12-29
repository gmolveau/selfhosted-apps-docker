# Nextcloud + Collabora

This stack runs [Nextcloud](https://github.com/nextcloud/docker) with MariaDB and
[Collabora Online](https://github.com/CollaboraOnline/online) for in-browser office
document editing.

## Configuration

From this directory, create the service environment file:

```bash
cp example.env .env
```

Set `MYSQL_ROOT_PASSWORD`, `MYSQL_PASSWORD`, `MYSQL_DATABASE`, and `MYSQL_USER` in
`.env`. Set `ROOT_DOMAIN` in the root `.env` (see `../example.env`); Collabora uses it
to restrict its allowed Nextcloud domain.

- Database: `./volumes/nextcloud_db` is mounted at `/var/lib/mysql`.
- Nextcloud data: `./volumes/nextcloud_data` is mounted at `/var/www/html`.

Back up both directories before upgrades. Collabora serves HTTPS with a self-signed
certificate internally; Traefik is configured to skip verification for that backend.

## Start

Start Traefik first to create the external `traefik-nextcloud` and
`traefik-collabora` networks. Then, from the repository root:

```bash
just up-one nextcloud-collabora
```

- Nextcloud: `https://nextcloud.${ROOT_DOMAIN}`
- Collabora: `https://collabora.${ROOT_DOMAIN}`

Running `just up` handles the startup order automatically. Nextcloud and Collabora
communicate over the internal `nextcloud-collabora` network, separately from Traefik
and the MariaDB-only `nextcloud` network.

## Upgrading MariaDB (major version)

Major upgrades are one-way: **back up first**, then let the container run
`mariadb-upgrade` on first boot. The following commands are run from the repository
root:

```bash
# 1. Dump the database using the credentials inside the container.
docker exec nextcloud_db sh -c 'mariadb-dump -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" --single-transaction "$MYSQL_DATABASE"' > nextcloud-collabora/backup_nextcloud_$(date +%F).sql

# 2. Stop the stack and snapshot the data directory.
just down-one nextcloud-collabora
tar czf nextcloud-collabora/backup_nextcloud_db_datadir_$(date +%F).tar.gz -C nextcloud-collabora volumes/nextcloud_db

# 3. Update the MariaDB image tag/digest in compose.yml, then start the stack.
just up-one nextcloud-collabora

# 4. Watch the database upgrade, then check Nextcloud.
docker logs -f nextcloud_db
docker exec --user www-data nextcloud_app php occ status
docker exec --user www-data nextcloud_app php occ db:add-missing-indices
```

Stop following the logs with `Ctrl-C` before running the Nextcloud checks. To roll
back, stop the stack, restore the data-directory tarball, revert the image change, and
start the stack again. Store the SQL dump and data snapshot securely; both contain
sensitive data.

## After a Nextcloud major upgrade

Run the upgrade and repair commands after updating the Nextcloud image:

```bash
docker exec --user www-data nextcloud_app php occ upgrade
docker exec --user www-data nextcloud_app php occ maintenance:repair
```

## References

- [Nextcloud Docker image](https://github.com/nextcloud/docker)
- [Collabora Online](https://github.com/CollaboraOnline/online)
- [Nextcloud client login troubleshooting](https://help.nextcloud.com/t/connection-wizard-is-looping-between-log-in-and-grant-access/46809/6)

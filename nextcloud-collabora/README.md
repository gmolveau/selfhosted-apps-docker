# Nextcloud + Collabora

<https://github.com/nextcloud/docker>

<https://github.com/CollaboraOnline/online>

<https://mondedie.fr/d/10423-tuto-installer-collabora-online-avec-nextcloud-nginx-et-docker>

<https://gist.github.com/gmolveau/f7837eb7ecd09bf65aede4ac38fe9ef4#gistcomment-3597286>

- Rename `example.env` to `.env` and edit the variables

## Upgrading mariadb (major version)

Major upgrades are one-way (no downgrade): **backup first**, then let the
container run `mariadb-upgrade` on first boot (automatic in the official image).

```bash
cd nextcloud-collabora
# 1. dump
docker exec nextcloud_db mariadb-dump -unextcloud -p"${MYSQL_PASSWORD}" --single-transaction nextcloud > backup_nextcloud_$(date +%F).sql
# 2. stop the stack and snapshot the datadir
docker compose down
tar czf backup_nextcloud_db_datadir_$(date +%F).tar.gz volumes/nextcloud_db
# 3. upgrade
docker compose up -d
docker compose logs -f nextcloud_db # watch for mariadb-upgrade output
# 4. check nextcloud
docker exec --user www-data nextcloud_app php occ status
docker exec --user www-data nextcloud_app php occ db:add-missing-indices
```

Rollback if something went wrong: `docker compose down`, restore the datadir
from the tarball, revert the `image:` line, `docker compose up -d`.

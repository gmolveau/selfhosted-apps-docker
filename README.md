# Docker Home Server

## Configuration

Copy `example.env` to `.env` at the repo root and set:

```bash
ROOT_DOMAIN=example.com          # Base domain for service hostnames
LETSENCRYPT_EMAIL=you@example.com
TZ=Europe/Paris
PUID=1000
PGID=1000
TRAEFIK_BASIC_AUTH=admin:$$apr1$$...  # htpasswd -nb admin YOUR_PASSWORD
```

The `justfile` loads this file automatically (`set dotenv-load`). Each service can
also have its own `.env` for service-specific variables (API keys, passwords, etc.).
Before running `just up`, review the available service documentation. For services
with an `example.env`, copy it to `.env` and fill in the values. Some services also
require host paths, devices, or local files such as `nginx-static/.htpasswd`.

## Usage

```bash
just                 # List available commands
just up              # Pull/build and start all services in order
just down            # Stop all services (Traefik last)
just up-one sonarr   # Pull/build, start, and await a single service's readiness
just down-one sonarr # Stop a single service
just logs traefik    # Follow logs for a service
just vpn-check       # Check Gluetun health and host/VPN public IPv4 addresses
just pull            # Pull latest images for all services
just validate        # Validate all compose files
```

`just up` also runs `docker system prune -f` after starting the services. Startup uses
Docker Compose's `--wait` option, so each app must be running or healthy before the
next one starts. To change the 300-second per-app timeout, run
`just WAIT_TIMEOUT=600 up`.

## Traefik reverse proxy with Let's Encrypt

- reverse-proxy : <https://traefik.io/traefik/>
- automatic HTTPS with Let's Encrypt (HTTP challenge)
- with dedicated per-backend `traefik-*` Docker networks, including `traefik-arr`
  for apps sharing Gluetun's network namespace
- routing configured via a centralized dynamic file (`traefik/config/dynamic.yml`)
- no Docker socket required — file provider only
- public service hostnames derived from `ROOT_DOMAIN` (e.g. `sonarr.example.com`, `radarr.example.com`), with aliases such as `tools`, `pdf`, and `files` configured in the dynamic file

After migrating and fully stopping the stack, remove the legacy `proxy` network with
`docker network rm proxy` if no external containers still use it.

## Search engine crawler blocking

- `robots` — serves a centralized `robots.txt` that asks crawlers not to index the root domain or any service subdomain. Traefik intercepts only `/robots.txt`; all other paths continue to their applications. This complements the `noindex, nofollow` response header but is not access control. See `robots/README.md`.

## Services

### Media and downloads

- `Prowlarr` — indexer manager; connects to torrent/usenet indexers and feeds them to the other *arrs
- `FlareSolverr` — Prowlarr companion for indexers protected by Cloudflare
- `Sonarr` — monitors and auto-downloads TV shows
- `Radarr` — same as Sonarr but for movies
- `Lidarr` — same concept but for music
- `Bazarr` — auto-downloads subtitles for Sonarr/Radarr media
- `qBittorrent` — torrent client that downloads through Gluetun
- `Gluetun` — VPN container and shared network namespace for the download/*arr apps
- `Jellyfin` — open-source media server for movies, shows, music, and more
- `Seerr` (in `seer/`) — media request management for Jellyfin and the *arr stack

qBittorrent, Prowlarr, FlareSolverr, Sonarr, Radarr, Lidarr, and Bazarr use
`network_mode: container:gluetun`. Sibling apps connect through `127.0.0.1`; Traefik,
Seerr, and Jellyfin use Gluetun's aliases on dedicated media networks. Start Gluetun
before these apps and recreate the apps after recreating Gluetun. `just up` and
`just up-one` wait for Gluetun's health check before starting dependents; `just down`
preserves the shutdown order.

### Other applications

- `Filebrowser` — web-based file management for `~/files`
- `FreshRSS` — self-hosted RSS feed reader
- `IT-Tools` — collection of developer and IT utilities at `tools.${ROOT_DOMAIN}`
- `Nextcloud` + `Collabora` — file synchronization and online office editing, with MariaDB
- `nginx-static` — basic-auth static file server for `~/files` at `files.${ROOT_DOMAIN}`
- `Stirling PDF` — PDF manipulation tools at `pdf.${ROOT_DOMAIN}`
- `Wallabag` — read-it-later application

## Adding a new service behind Traefik

1. Create the service's `compose.yml`, attach it to a new external
   `traefik-my-service` network, and add its directory to `UP_APPS` and `DOWN_APPS` in
   the root `justfile`
2. Add `traefik-my-service` to both the Traefik service and the top-level networks in
   `traefik/compose.yml`, then add a router and service entry in
   `traefik/config/dynamic.yml`:

```yml
http:
  routers:
    my-service:
      rule: 'Host(`my-service.{{ env "TMPL_ROOT_DOMAIN" }}`)'
      service: my-service
      entryPoints: [websecure]
      tls:
        certResolver: le
      middlewares: [securityHeaders]
  services:
    my-service:
      loadBalancer:
        servers:
          - url: "http://my_service_container:80"
```

3. If the service needs its own domain for internal config, reference it in its `compose.yml`:

```yml
environment:
  - MY_APP_URL=https://my-service.${ROOT_DOMAIN:?}
```

4. Document any required environment variables or local setup in the service's README
   and provide an `example.env` when needed

## Docker Compose guidelines

- Use `compose.yml`; the Compose `version` field is obsolete
- For each local volume, track a `.gitignore` that ignores the volume's contents:

  ```gitignore
  *
  !.gitignore
  ```

- Keep secrets in gitignored `.env` files and use `${VARIABLE:?}` when a missing
  variable should prevent the container from starting

```yml
services:
  unique_service_name:
    container_name: unique_service_name
    image: CHANGE_ME
    restart: on-failure:5
    user: ${PUID:?}:${PGID:?}
    expose:
      - "80"
    environment:
      - TZ=${TZ:-Europe/Paris}
    volumes:
      - ./volumes/change_me:/change_me
    networks:
      - traefik-change-me

networks:
  traefik-change-me:
    external: true
```

## Misc

### Orange specific

if your ISP is Orange, check that your livebox has the IP loopback option (https://assistance.orange.fr/livebox-modem/toutes-les-livebox-et-modems/installer-et-utiliser/piloter-et-parametrer-votre-materiel/le-parametrage-avance-reseau-nat-pat-ip/dns/livebox-4-le-loopback_243342-785338 [archive.org](https://web.archive.org/web/20210408185518/https://assistance.orange.fr/livebox-modem/toutes-les-livebox-et-modems/installer-et-utiliser/piloter-et-parametrer-votre-materiel/le-parametrage-avance-reseau-nat-pat-ip/dns/livebox-4-le-loopback_243342-785338))

required : livebox version >= 4

### OVH specific

if your ISP gives you a dynamic IP address, with a domain at OVH you can use `ddclient` to update your DNS.

- source : https://www.tombarbette.be/dynamic-dns-with-ovh/ ([archive.org](https://web.archive.org/web/20210408185458/https://www.tombarbette.be/dynamic-dns-with-ovh/))

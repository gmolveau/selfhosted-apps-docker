# Docker Home Server

## Configuration

Copy `example.env` to `.env` at the repo root and set:

```bash
ROOT_DOMAIN=example.com          # All services are exposed as <service>.${ROOT_DOMAIN}
LETSENCRYPT_EMAIL=you@example.com
PUID=1000
PGID=1000
TRAEFIK_BASIC_AUTH=admin:$$apr1$$...  # htpasswd -nb admin YOUR_PASSWORD
```

The `justfile` loads this file automatically (`set dotenv-load := true`). Each service
can still have its own `.env` for service-specific variables (API keys, passwords, etc.).

## Usage

```bash
just up              # Start all services in order
just down            # Stop all services in reverse order
just up-one sonarr   # Start a single service
just down-one sonarr # Stop a single service
just logs traefik    # Follow logs for a service
just pull            # Pull latest images for all services
just validate        # Validate all compose files
```

## Traefik reverse proxy with Let's Encrypt

- reverse-proxy : <https://traefik.io/traefik/>
- automatic HTTPS with Let's Encrypt (HTTP challenge)
- with a dedicated docker network `proxy`
- routing configured via a centralized dynamic file (`traefik/config/dynamic.yml`)
- no Docker socket required — file provider only
- all subdomains derived from `ROOT_DOMAIN` (e.g. `sonarr.example.com`, `radarr.example.com`)

## Search engine crawler blocking

- `robots` — serves a centralized `robots.txt` that asks crawlers not to index the root domain or any service subdomain. Traefik intercepts only `/robots.txt`; all other paths continue to their applications. This complements the `noindex, nofollow` response header but is not access control. See `robots/README.md`.

## media + `*arr` stack

- `Prowlarr` — indexer manager; connects to torrent/usenet indexers and feeds them to the other *arrs
- `Sonarr` — monitors and auto-downloads TV shows
- `Radarr` — same as Sonarr but for movies
- `Lidarr` — same concept but for music
- `Readarr` — same concept but for books/ebooks
- `Bazarr` — auto-downloads subtitles for your Sonarr/Radarr media
- `Unpackerr` — watches download folders and extracts archives (.rar etc.) after completion
- `qBittorrent` — the torrent client that does the downloading through Gluetun's HTTP proxy
- `Gluetun` — VPN container that other containers route their traffic through
- `Jellyfin` — open source media server that organizes and streams your movies/shows/music to any device

## Adding a new service behind Traefik

1. Add the service to the `proxy` network in its `compose.yml`
2. Add a router and service entry in `traefik/config/dynamic.yml`:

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

## Docker compose guidelines example

- create a `./volumes/CHANGE_ME/.gitkeep` file for each local volume required

- `docker-compose.yml` file

```yml
version: '3.5'

services:
  unique_service_name:
    container_name: unique_service_name
    hostname: unique_service_name
    restart: on-failure:5
    expose:
      - 80
    environment:
      # general
      - TZ=${TZ:-Europe/Paris}
      # app
    volumes:
      - ./volumes/CHANGE_ME:/CHANGE_ME
    networks:
      - proxy
      - unique_network_name # if necessary

networks:
  proxy:
    external: true
  unique_network_name:
    name: unique_network_name
```

## Misc

### Orange specific

if your ISP is Orange, check that your livebox has the IP loopback option (https://assistance.orange.fr/livebox-modem/toutes-les-livebox-et-modems/installer-et-utiliser/piloter-et-parametrer-votre-materiel/le-parametrage-avance-reseau-nat-pat-ip/dns/livebox-4-le-loopback_243342-785338 [archive.org](https://web.archive.org/web/20210408185518/https://assistance.orange.fr/livebox-modem/toutes-les-livebox-et-modems/installer-et-utiliser/piloter-et-parametrer-votre-materiel/le-parametrage-avance-reseau-nat-pat-ip/dns/livebox-4-le-loopback_243342-785338))

required : livebox version >= 4

### OVH specific

if your ISP gives you a dynamic IP address, with a domain at OVH you can use `ddclient` to update your DNS.

- source : https://www.tombarbette.be/dynamic-dns-with-ovh/ ([archive.org](https://web.archive.org/web/20210408185458/https://www.tombarbette.be/dynamic-dns-with-ovh/))

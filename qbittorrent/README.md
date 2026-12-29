# qBittorrent

[qBittorrent](https://www.qbittorrent.org/) is the torrent client for the media stack,
using the [docker-qbittorrent-nox image](https://github.com/qbittorrent/docker-qbittorrent-nox).
It shares Gluetun's network namespace, so its outbound traffic and DNS go through the
VPN.

## Configuration

Set `ROOT_DOMAIN`, `PUID`, and `PGID` in the root `.env` (see `../example.env`), and
configure the VPN in `gluetun/.env` as described in `gluetun/README.md`. qBittorrent
does not use a service-specific `.env` file.

- Configuration: `./volumes/config` is mounted at `/config`.
- Media and downloads: `~/files` is mounted at `/data`.

Ensure these host directories are writable by `PUID:PGID`. Gluetun provides the
`qbittorrent` alias to outside clients on its dedicated media networks; sibling apps
use `127.0.0.1`.

## Start

Start Traefik and Gluetun first, then start qBittorrent from the repository root:

```bash
just up-one traefik
just up-one gluetun
just up-one qbittorrent
```

Running `just up` handles the complete startup order automatically. Recreate
qBittorrent after recreating Gluetun so it rejoins the new network namespace.

The WebUI is available at `https://qbittorrent.${ROOT_DOMAIN}`. For qBittorrent versions
that generate a temporary password, retrieve it with `docker logs qbittorrent`, then
change it under **Tools → Options → WebUI → Authentication**.

## Connect Sonarr, Radarr, or Lidarr

Add a qBittorrent download client with:

- **Host:** `127.0.0.1` (Sonarr, Radarr, and Lidarr share qBittorrent's network
  namespace)
- **Port:** `8080`
- **Username/password:** your qBittorrent WebUI credentials

Set qBittorrent's default save path to `/data/downloads`, or another path under
`/data`. This maps to `~/files/downloads` on the host and is visible at the same
container path in the *arr services.

## Test your torrent IP

- <https://www.whatismyip.net/tools/torrent-ip-checker/index.php>
- <http://checkmyip.torrentprivacy.com/>

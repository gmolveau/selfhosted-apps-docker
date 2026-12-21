# qBittorrent

<https://github.com/qbittorrent/docker-qbittorrent-nox>

qBittorrent uses Gluetun's HTTP proxy settings and the `proxy`/`vpn`/`arr` Docker networks. It does not share Gluetun's network namespace.

## Setup

1. Set `ROOT_DOMAIN`, `PUID` and `PGID` in the root `.env` (see `example.env`).
2. Make sure `./volumes/config` is writable by `PUID:PGID`.
3. Start Gluetun before this stack. `just up` from the repository root handles the ordering; to start only these services:

   ```bash
   docker compose -f ../gluetun/compose.yml up -d
   docker compose up -d
   ```

The WebUI is available at `https://qbittorrent.${ROOT_DOMAIN}`. For qBittorrent versions that generate a temporary password, retrieve it with `docker logs qbittorrent`, then change it under **Tools → Options → WebUI → Authentication**.

## Connect Sonarr, Radarr or Lidarr

Add a qBittorrent download client with:

- **Host:** `qbittorrent` (the service name on the `arr` network)
- **Port:** `8080`
- **Username/password:** your qBittorrent WebUI credentials

Set qBittorrent's default save path to `/data/downloads`, or another path under `/data`. This directory maps to `~/files/downloads` on the host and is visible at the same container path in the `*arr` services.

## Test your torrent IP

- <https://www.whatismyip.net/tools/torrent-ip-checker/index.php>
- <http://checkmyip.torrentprivacy.com/>

# Gluetun

[Gluetun](https://github.com/qdm12/gluetun) provides the VPN connection used by
qBittorrent, Prowlarr, and FlareSolverr through its internal HTTP proxy at
`gluetun:8888`. It also owns the external `vpn` and `arr` networks used by the media
stack. It does not expose a WebUI through Traefik.

## Configuration

From this directory, create the service environment file:

```bash
cp example.env .env
```

Set `VPN_SERVICE_PROVIDER`, `WIREGUARD_PRIVATE_KEY`, `SERVER_COUNTRIES`, and
`SERVER_CATEGORIES` in `.env`. The Compose file uses WireGuard; see the
[Gluetun setup documentation](https://github.com/qdm12/gluetun-wiki/tree/main/setup)
for provider-specific requirements.

`NORDVPN_ACCESS_TOKEN` is used only by the optional NordVPN helper script, not directly
by the Compose file. To retrieve a NordLynx private key with that script:

```bash
uv run nordvpn_wireguard.py
```

The script requires [uv](https://docs.astral.sh/uv/) and reads the token from
`gluetun/.env`. Put the printed private key in `WIREGUARD_PRIVATE_KEY` and keep both
values secret.

## Start

From the repository root:

```bash
just up-one gluetun
```

Start Gluetun before qBittorrent, Prowlarr, and the *arr services so their external
networks and VPN proxy are available. Running `just up` handles the startup order
automatically.

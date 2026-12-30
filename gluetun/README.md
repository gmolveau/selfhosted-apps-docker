# Gluetun

[Gluetun](https://github.com/qdm12/gluetun) provides the VPN connection and shared
network namespace used by qBittorrent, Prowlarr, FlareSolverr, Sonarr, Radarr, Lidarr,
and Bazarr. Dedicated `traefik-arr` and `seer-arr` networks provide aliases to
Traefik and Seerr; sibling apps use `127.0.0.1`. Gluetun does not expose a WebUI
through Traefik. The legacy HTTP proxy is disabled by default; set `HTTPPROXY=on` in
`gluetun/.env` only if an external consumer still needs it.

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

## Check

From the repository root, run:

```bash
just vpn-check
```

The recipe checks Gluetun's health and compares the host and Gluetun public IPv4
addresses using [api.ipify.org](https://api.ipify.org/). Different addresses are
expected; matching addresses produce an error. Running the check discloses both
addresses to that service. This is a point-in-time IPv4 check, not an exhaustive
DNS or IPv6 leak test.

## Start

From the repository root:

```bash
just up-one traefik
just up-one gluetun
```

Traefik creates the dedicated `traefik-*` networks, including `traefik-arr`; Gluetun
creates `seer-arr`. Start Gluetun before qBittorrent, Prowlarr, FlareSolverr, the
*arr services, and Seerr. After recreating Gluetun, recreate all of those consumers
so they rejoin its network namespace or networks.

`just up-one gluetun` uses Docker Compose's `--wait` option to wait for Gluetun's
own health check to pass before returning. `just up` starts apps sequentially, so
Gluetun is healthy before its dependents start. The per-app timeout is 300 seconds
by default; override it with, for example, `just WAIT_TIMEOUT=600 up`.

Running `just up` and `just down` handles the order automatically.

When migrating from the old proxy-based configuration, use a full restart to avoid
old containers and Gluetun's new aliases answering the same hostnames temporarily:

```bash
just down
```

The old `arr`, `vpn`, and `proxy` networks are no longer used by this repository.
Remove any that exist only if no external containers still need them, then start the
stack:

```bash
docker network rm arr vpn proxy
just up
```

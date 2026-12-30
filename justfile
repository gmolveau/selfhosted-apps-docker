# Load root .env — variables are available to all recipes and docker compose
set dotenv-load

# Default recipe: show available commands
default:
    @just --list

# Apps in startup order (traefik networks first; gluetun before media consumers)
UP_APPS := "traefik robots filebrowser freshrss gluetun sonarr radarr lidarr bazarr prowlarr qbittorrent seer it-tools nextcloud-collabora nginx-static jellyfin stirling-pdf wallabag"

# Apps sharing Gluetun's network namespace, plus Seerr's seer-arr network.
# Prowlarr's Compose project also starts FlareSolverr in the same namespace.
GLUETUN_DEPENDENTS := "sonarr radarr lidarr bazarr prowlarr qbittorrent seer"
GLUETUN_WAIT_SECONDS := "300"

# Apps in shutdown order (clients before network owners; traefik last)
DOWN_APPS := "filebrowser freshrss jellyfin seer sonarr radarr lidarr bazarr prowlarr qbittorrent gluetun it-tools nextcloud-collabora nginx-static stirling-pdf wallabag robots traefik"

# Start all services in order, waiting for Gluetun before its dependents
up:
    #!/usr/bin/env bash
    set -euo pipefail
    for app in {{ UP_APPS }}; do
        just GLUETUN_WAIT_SECONDS={{ GLUETUN_WAIT_SECONDS }} up-one "$app"
    done
    docker system prune -f

# Stop all services in the configured order
down:
    #!/usr/bin/env bash
    set -euo pipefail
    for app in {{ DOWN_APPS }}; do
        echo "=== Stopping $app ==="
        (cd "$app" && docker compose down)
    done

# Start a single service, waiting for Gluetun first when required
up-one app:
    #!/usr/bin/env bash
    set -euo pipefail
    case " {{ GLUETUN_DEPENDENTS }} " in
        *" {{ app }} "*)
            just GLUETUN_WAIT_SECONDS={{ GLUETUN_WAIT_SECONDS }} wait-gluetun
            ;;
    esac
    echo "=== Starting {{ app }} ==="
    (cd "{{ app }}" && \
        docker compose pull --ignore-buildable && \
        docker compose build --pull && \
        docker compose up --no-build -d)
    if [[ "{{ app }}" == "gluetun" ]]; then
        just GLUETUN_WAIT_SECONDS={{ GLUETUN_WAIT_SECONDS }} wait-gluetun
    fi

# Wait for Gluetun's own health check before starting dependent apps
wait-gluetun:
    #!/usr/bin/env bash
    set -euo pipefail
    timeout={{ GLUETUN_WAIT_SECONDS }}
    interval=5
    echo "=== Waiting for Gluetun health check (timeout: ${timeout}s) ==="
    for ((elapsed=0; elapsed<timeout; elapsed+=interval)); do
        if ! docker inspect gluetun >/dev/null 2>&1; then
            echo "ERROR: gluetun container not found; start it with 'just up-one gluetun'." >&2
            exit 1
        fi
        if docker exec gluetun /gluetun-entrypoint healthcheck >/dev/null 2>&1; then
            echo "=== Gluetun is healthy ==="
            exit 0
        fi
        if [[ -z "$(docker ps --filter name='^/gluetun$' --quiet)" ]]; then
            echo "ERROR: gluetun is not running; check 'docker logs gluetun'." >&2
            exit 1
        fi
        if ((timeout - elapsed < interval)); then
            sleep "$((timeout - elapsed))"
        else
            sleep "$interval"
        fi
    done
    echo "ERROR: timed out after ${timeout}s waiting for Gluetun; check 'docker logs gluetun'." >&2
    exit 1

# Stop a single service (e.g. just down-one sonarr)
down-one app:
    cd "{{ app }}" && docker compose down

# Show logs for a service (e.g. just logs traefik)
logs app:
    cd "{{ app }}" && docker compose logs -f

# Check Gluetun health and compare host/VPN public IPv4 addresses
vpn-check:
    #!/usr/bin/env bash
    set -euo pipefail
    if ! docker inspect gluetun >/dev/null 2>&1; then
        echo "ERROR: gluetun container not found; start it with 'just up-one gluetun'." >&2
        exit 1
    fi
    if ! docker exec gluetun /gluetun-entrypoint healthcheck >/dev/null 2>&1; then
        echo "ERROR: gluetun is not healthy; check 'docker logs gluetun'." >&2
        exit 1
    fi
    if ! host_ip="$(curl -4fsS --max-time 10 https://api.ipify.org)"; then
        echo "ERROR: could not determine the host public IPv4." >&2
        exit 1
    fi
    if ! vpn_ip="$(docker exec gluetun wget -4 -qO- -T 10 https://api.ipify.org)"; then
        echo "ERROR: could not determine Gluetun's public IPv4." >&2
        exit 1
    fi
    printf 'Host public IPv4: %s\nVPN public IPv4:  %s\n' "$host_ip" "$vpn_ip"
    if [[ "$host_ip" == "$vpn_ip" ]]; then
        echo "ERROR: addresses match; traffic may be bypassing the VPN." >&2
        exit 1
    fi
    echo "OK: gluetun is healthy and its public IPv4 differs from the host."

# Pull latest images for all services
pull:
    #!/usr/bin/env bash
    set -euo pipefail
    for app in {{ UP_APPS }}; do
        echo "=== Pulling $app ==="
        (cd "$app" && docker compose pull --ignore-buildable)
    done

# Validate all compose files
validate:
    #!/usr/bin/env bash
    set -euo pipefail
    for app in {{ UP_APPS }}; do
        echo "=== Validating $app ==="
        (cd "$app" && docker compose config -q)
    done

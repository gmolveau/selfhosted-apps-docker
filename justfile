# Load root .env — variables are available to all recipes and docker compose
set dotenv-load

# Default recipe: show available commands
default:
    @just --list

# Apps in startup order (traefik networks first; gluetun before media consumers)
UP_APPS := "traefik robots filebrowser freshrss gluetun sonarr radarr lidarr bazarr prowlarr qbittorrent seer it-tools nextcloud-collabora nginx-static jellyfin stirling-pdf wallabag"

# Apps in shutdown order (clients before network owners; traefik last)
DOWN_APPS := "filebrowser freshrss jellyfin seer sonarr radarr lidarr bazarr prowlarr qbittorrent gluetun it-tools nextcloud-collabora nginx-static stirling-pdf wallabag robots traefik"

# Start all services in order
up:
    #!/usr/bin/env bash
    set -euo pipefail
    for app in {{ UP_APPS }}; do
        echo "=== Starting $app ==="
        (cd "$app" && \
            docker compose pull --ignore-buildable && \
            docker compose build --pull && \
            docker compose up --no-build -d)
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

# Start a single service (e.g. just up-one sonarr)
up-one app:
    #!/usr/bin/env bash
    set -euo pipefail
    cd "{{ app }}" && \
        docker compose pull --ignore-buildable && \
        docker compose build --pull && \
        docker compose up --no-build -d

# Stop a single service (e.g. just down-one sonarr)
down-one app:
    cd "{{ app }}" && docker compose down

# Show logs for a service (e.g. just logs traefik)
logs app:
    cd "{{ app }}" && docker compose logs -f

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

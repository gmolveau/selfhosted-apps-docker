#!/bin/sh

set -e

if [ ! -f /tmp/.htpasswd ] || [ ! -r /tmp/.htpasswd ]; then
  echo >&2 "/tmp/.htpasswd must be mounted and readable"
  exit 1
fi

# Create temp directories referenced by nginx.conf.tmpl — the container runs
# as a non-root user, so nginx cannot create them itself
mkdir -p /tmp/nginx/client_temp /tmp/nginx/proxy_temp /tmp/nginx/fastcgi_temp /tmp/nginx/uwsgi_temp /tmp/nginx/scgi_temp
sed \
  -e "s/##CLIENT_MAX_BODY_SIZE##/$CLIENT_MAX_BODY_SIZE/g" \
  -e "s/##WORKER_PROCESSES##/$WORKER_PROCESSES/g" \
  -e "s/##PORT##/$PORT/g" \
  nginx.conf.tmpl > /tmp/nginx.conf

exec nginx -c /tmp/nginx.conf -g "daemon off;"

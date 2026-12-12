FROM docker.io/nginxproxy/nginx-proxy:1.11.9-alpine@sha256:02b7d3cf3d97b456ed44ffb36fb7e55d5f0a6636acb0ad8dc7e7d6b5c486bb6c

COPY proxy.conf /etc/nginx/proxy.conf
COPY uploadsize.conf /etc/nginx/conf.d/uploadsize.conf

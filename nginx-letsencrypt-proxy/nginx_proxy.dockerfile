FROM docker.io/nginxproxy/nginx-proxy:1.11.8-alpine@sha256:d2223998c0d7556a7f1a7cddfca5acd181635e0aae4ea574540785cc304f81c9

COPY proxy.conf /etc/nginx/proxy.conf
COPY uploadsize.conf /etc/nginx/conf.d/uploadsize.conf

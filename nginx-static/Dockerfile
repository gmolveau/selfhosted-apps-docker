FROM docker.io/nginxinc/nginx-unprivileged:1.31-alpine-slim@sha256:a8cb0f33d51fa107c96fd2bd3a71aaf564ec131e9d2bdf8700944f0ed8b170d7

VOLUME /var/www/html

ENV PORT=8080
ENV CLIENT_MAX_BODY_SIZE=10G
ENV WORKER_PROCESSES=auto

COPY run.sh /
COPY nginx.conf.tmpl /

STOPSIGNAL SIGQUIT

ENTRYPOINT ["/run.sh"]


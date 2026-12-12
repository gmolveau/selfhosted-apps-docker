FROM docker.io/library/nginx:mainline-alpine@sha256:15306c4d74667b1bc983f3683fd35331b2eceb1325c860df6905b568b3a0ebbb

VOLUME /var/www/html

RUN apk add --no-cache --update \
    apache2-utils \
    && rm -f /etc/nginx/conf.d/*

ENV PORT 80
ENV CLIENT_MAX_BODY_SIZE 10G
ENV WORKER_PROCESSES auto

COPY run.sh /
COPY nginx.conf.tmpl /

STOPSIGNAL SIGQUIT

ENTRYPOINT ["/run.sh"]


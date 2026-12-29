# Robots

A minimal, unprivileged Nginx service provides one crawler policy for the whole stack:

```txt
User-agent: *
Disallow: /
```

Traefik routes `/robots.txt` on the root domain and its direct subdomains to this
container. Other paths continue to their respective applications.

This asks cooperative search engines not to crawl or index private services. It
complements the `X-Robots-Tag: noindex, nofollow` response header applied by Traefik.
A `robots.txt` file is advisory, not access control: clients can ignore it, so
authentication and network restrictions are still required.

## Configuration and start

Set `ROOT_DOMAIN`, `PUID`, and `PGID` in the root `.env` (see `../example.env`). Edit
`config/robots.txt` to change the crawler policy; Nginx configuration is in
`config/default.conf`.

Start Traefik first to create the external `traefik-robots` network. Then, from the
repository root:

```bash
just up-one robots
```

Running `just up` handles the startup order automatically.

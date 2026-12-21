# Robots

A minimal, unprivileged Nginx service that provides one crawler policy for the
whole stack:

```txt
User-agent: *
Disallow: /
```

Traefik routes `/robots.txt` on the root domain and its direct subdomains to this
container. Other paths continue to their respective applications.

This asks cooperative search engines not to crawl or index private services. It
complements the `X-Robots-Tag: noindex, nofollow` response header already applied
by Traefik. A `robots.txt` file is advisory, not access control: clients can
ignore it, so authentication and network restrictions are still required.

Start it with `just up-one robots`. Edit `config/robots.txt` to change the policy.

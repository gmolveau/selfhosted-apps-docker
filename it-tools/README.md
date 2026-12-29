# IT-Tools

[IT-Tools](https://github.com/CorentinTh/it-tools) is a collection of useful tools for
developers and IT professionals. A live demo is available at <https://it-tools.tech/>.

The service is a static web application with no persistent volume and no
service-specific `.env` file.

## Start

Set `ROOT_DOMAIN` in the root `.env` and start Traefik first to create the external
`traefik-it-tools` network. Then, from the repository root:

```bash
just up-one it-tools
```

The application is available at `https://tools.${ROOT_DOMAIN}`. Running `just up`
starts Traefik and IT-Tools in the required order.

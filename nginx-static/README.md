# Nginx static files server with Basic Auth

Generate the `.htpasswd` file on the host before starting the service:

```bash
cd nginx-static
htpasswd -Bc .htpasswd USERNAME
```

The command prompts for the password without putting it in the shell history or
container environment. Omit `-c` when adding or updating users in an existing
file. The host needs Apache's `htpasswd` utility.

The service uses the unprivileged Nginx image directly with the read-only
`nginx.conf` mounted from this directory; no custom image build is required.

`.htpasswd` is gitignored and mounted read-only into the container. Ensure it is
readable by the configured `PUID`, then start the service from the repository
root:

```bash
just up-one nginx-static
```

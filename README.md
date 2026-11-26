# nextjs-vps-starter

Self-host a Next.js app on any VPS for the price of the VPS: Docker, automatic HTTPS, a free
page cache that acts like a CDN, and deploy-on-push without a CI service.

This is the setup [Devoun](https://www.devoun.com/) moved to after outgrowing a hobby hosting
plan. It serves production sites today.

```
Internet ─▶ Traefik      HTTPS (Let's Encrypt), gzip/brotli, apex → www
         ─▶ nginx cache   pages cached 10 min (refreshed in the background), /_next/static 1 year
         ─▶ Next.js       standalone server in Docker (output: 'standalone')
```

## Why

- **Predictable cost.** One €5–20/month VPS instead of usage-based billing that can pause your
  site when traffic spikes.
- **Fast without a paid CDN.** nginx serves cached pages from memory and disk; hashed build files
  are cached for a year. `X-Cache: HIT` shows it working.
- **No CI needed.** A systemd timer checks `main` every 2 minutes and deploys new commits. A failed
  build leaves the running site untouched.
- **App Router safe.** The cache key separates HTML from React Server Component payloads
  (`RSC` and `Next-Router-*` headers), the classic bug when caching Next.js behind a proxy.

## Quick start

On a fresh Ubuntu/Debian VPS with Docker installed, and DNS A records for `example.com` and
`www.example.com` pointing at it:

```bash
git clone https://github.com/devoun-official/nextjs-vps-starter /opt/nextjs-site
cd /opt/nextjs-site
cp .env.example .env            # set DOMAIN and ACME_EMAIL
cp app.env.example app.env      # runtime secrets for your app (never committed)
git clone https://github.com/you/your-next-app app
cp Dockerfile app/              # if your app doesn't have one yet
./deploy.sh
```

In your app, set `output: 'standalone'` in `next.config.js` / `next.config.ts`.

### Deploy on push

```bash
cp systemd/autodeploy.* /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now autodeploy.timer
journalctl -u autodeploy -f     # watch deploys
```

For a private repository, add a read-only
[deploy key](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/managing-deploy-keys)
on the server.

## Files

| File | What it does |
|---|---|
| `docker-compose.yml` | Traefik, the nginx cache and your app |
| `nginx.conf` | Cache rules: static assets 1 year, pages 10 minutes, `/api` never |
| `Dockerfile` | Multi-stage build of a Next.js standalone server on Node 22 |
| `deploy.sh` | Pull, build, restart, empty the cache |
| `autodeploy.sh` + `systemd/` | Deploy when `main` has a new commit |

## Notes

- **Per-user pages** (dashboards, carts) must not be cached: add their paths to the `/api`
  location in `nginx.conf`, or send `Cache-Control: private` and remove `proxy_ignore_headers`
  for them.
- **Build-time public values** (`NEXT_PUBLIC_*`) are build args in `docker-compose.yml`;
  runtime secrets go in `app.env`.
- **Date-based publishing.** `BUILD_DATE` changes every day, so a daily `./deploy.sh`
  (cron or a systemd timer) rebuilds and releases posts dated today.
- **Several sites on one VPS.** Add a service per app and a `map $host` in `nginx.conf`.

## Need help?

Built and maintained by [Devoun](https://www.devoun.com/): AI agents and custom software, with
fixed prices and a money-back guarantee. If your Next.js app (or one built with Lovable, Bolt,
Replit or Cursor) needs to hold up in production,
[we can help](https://www.devoun.com/services/vibe-coding-rescue/).

Author: [Atta Ur Rehman](https://www.attarehman.com/), founder of Devoun.

## License

MIT

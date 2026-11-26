#!/usr/bin/env bash
# Pull, build, restart, then empty the page cache. A failed build leaves the running site untouched.
set -euo pipefail
cd "$(dirname "$0")"
git -C app pull -q --ff-only
export BUILD_DATE=$(date -u +%F)
docker compose build --pull app
docker compose up -d --remove-orphans
# Empty the nginx cache so new content shows at once.
docker compose exec -T cache sh -c 'find /var/cache/nginx -mindepth 1 -delete'
docker compose exec -T cache nginx -s reload
docker image prune -f >/dev/null
echo "deployed at $(date -u +%FT%TZ)"

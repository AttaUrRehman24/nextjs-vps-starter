#!/usr/bin/env bash
# Deploy on push without CI. systemd/autodeploy.timer runs this every 2 minutes; it deploys only
# when origin/main has a commit the server doesn't have yet. For a private repo, give the server
# a read-only GitHub deploy key.
set -euo pipefail
cd "$(dirname "$0")"
exec 9>/run/nextjs-deploy.lock
flock -n 9 || exit 0   # a deploy is already running
git -C app fetch -q origin main
if [[ $(git -C app rev-parse HEAD) != $(git -C app rev-parse origin/main) ]]; then
  ./deploy.sh
fi

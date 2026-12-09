#!/usr/bin/env bash
set -e
cd /app

if [ -z "$MONGODB_URI" ]; then
  echo "[start] MONGODB_URI not set - starting embedded MongoDB"
  mkdir -p /tmp/mongo-data
  mongod --dbpath /tmp/mongo-data --bind_ip 127.0.0.1 --port 27017 \
    --wiredTigerCacheSizeGB 0.25 --fork --logpath /tmp/mongod.log
  export MONGODB_URI="mongodb://127.0.0.1:27017/novacart_ecommerce"
  echo "[start] Seeding database"
  node node_modules/tsx/dist/cli.mjs scripts/seed.ts || echo "[start] seed failed (continuing)"
else
  echo "[start] Using external MONGODB_URI"
fi

echo "[start] Starting Next.js on port ${PORT:-10000}"
exec node node_modules/next/dist/bin/next start -H 0.0.0.0 -p "${PORT:-10000}"

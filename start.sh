#!/bin/sh
set -e

echo "Running database migrations..."
# CLI installé à part dans l'image (voir Dockerfile), config lue dans prisma.config.ts
node prisma-cli/node_modules/prisma/build/index.js migrate deploy

echo "Starting server..."
exec node server.js

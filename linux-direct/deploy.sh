#!/usr/bin/env bash
set -euo pipefail

POSTGRES_VERSION="${POSTGRES_VERSION:-17}"
POSTGRES_CONTAINER_NAME="${POSTGRES_CONTAINER_NAME:-openclaw-postgres}"
POSTGRES_DB="${POSTGRES_DB:-openclaw}"
POSTGRES_USER="${POSTGRES_USER:-openclaw}"
POSTGRES_PASSWORD="${POSTGRES_PASSWORD:-openclaw-password}"
POSTGRES_PORT="${POSTGRES_PORT:-5432}"
POSTGRES_DATA_DIR="${POSTGRES_DATA_DIR:-$PWD/data}"

mkdir -p "$POSTGRES_DATA_DIR"

echo "Deploying OpenClaw Postgres ${POSTGRES_VERSION} directly on Linux via Docker..."

docker run -d \
  --name "$POSTGRES_CONTAINER_NAME" \
  --restart unless-stopped \
  -p "$POSTGRES_PORT":5432 \
  -e POSTGRES_DB="$POSTGRES_DB" \
  -e POSTGRES_USER="$POSTGRES_USER" \
  -e POSTGRES_PASSWORD="$POSTGRES_PASSWORD" \
  -v "$POSTGRES_DATA_DIR":/var/lib/postgresql/data \
  "postgres:${POSTGRES_VERSION}"

echo "Postgres ${POSTGRES_VERSION} deployed as container '$POSTGRES_CONTAINER_NAME'."

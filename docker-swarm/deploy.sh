#!/usr/bin/env bash
set -euo pipefail

POSTGRES_VERSION="${POSTGRES_VERSION:-17}"
STACK_NAME="${STACK_NAME:-openclaw-postgres}"
POSTGRES_DB="${POSTGRES_DB:-openclaw}"
POSTGRES_USER="${POSTGRES_USER:-openclaw}"
POSTGRES_PASSWORD="${POSTGRES_PASSWORD:-openclaw-password}"
POSTGRES_PORT="${POSTGRES_PORT:-5432}"

TMP_STACK_FILE="$(mktemp)"
trap 'rm -f "$TMP_STACK_FILE"' EXIT

cat > "$TMP_STACK_FILE" <<YAML
version: "3.8"
services:
  postgres:
    image: postgres:${POSTGRES_VERSION}
    environment:
      POSTGRES_DB: ${POSTGRES_DB}
      POSTGRES_USER: ${POSTGRES_USER}
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
    ports:
      - "${POSTGRES_PORT}:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
    deploy:
      replicas: 1
      restart_policy:
        condition: on-failure

volumes:
  postgres_data:
YAML

echo "Deploying OpenClaw Postgres ${POSTGRES_VERSION} to Docker Swarm stack '${STACK_NAME}'..."
docker stack deploy -c "$TMP_STACK_FILE" "$STACK_NAME"
echo "Stack '${STACK_NAME}' deployed."

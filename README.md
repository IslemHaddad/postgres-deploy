# OpenClaw Postgres Deployment

This repository provides three deployment options for OpenClaw Postgres:

- `linux-direct/` — clone and run Postgres directly on Linux.
- `docker-swarm/` — deploy Postgres as a Docker Swarm stack.
- `kubernetes/` — deploy Postgres to Kubernetes in a configurable namespace.

Each option uses a `deploy.sh` entrypoint script and defaults to **Postgres 17**.

#!/usr/bin/env bash
set -euo pipefail

POSTGRES_VERSION="${POSTGRES_VERSION:-17}"
NAMESPACE="${NAMESPACE:-openclaw}"
APP_NAME="${APP_NAME:-openclaw-postgres}"
POSTGRES_DB="${POSTGRES_DB:-openclaw}"
POSTGRES_USER="${POSTGRES_USER:-openclaw}"
POSTGRES_PASSWORD="${POSTGRES_PASSWORD:-openclaw-password}"
POSTGRES_PORT="${POSTGRES_PORT:-5432}"

kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -

cat <<YAML | kubectl apply -n "$NAMESPACE" -f -
apiVersion: v1
kind: Secret
metadata:
  name: ${APP_NAME}-secret
type: Opaque
stringData:
  POSTGRES_DB: ${POSTGRES_DB}
  POSTGRES_USER: ${POSTGRES_USER}
  POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ${APP_NAME}
spec:
  replicas: 1
  selector:
    matchLabels:
      app: ${APP_NAME}
  template:
    metadata:
      labels:
        app: ${APP_NAME}
    spec:
      containers:
        - name: postgres
          image: postgres:${POSTGRES_VERSION}
          ports:
            - containerPort: 5432
          env:
            - name: POSTGRES_DB
              valueFrom:
                secretKeyRef:
                  name: ${APP_NAME}-secret
                  key: POSTGRES_DB
            - name: POSTGRES_USER
              valueFrom:
                secretKeyRef:
                  name: ${APP_NAME}-secret
                  key: POSTGRES_USER
            - name: POSTGRES_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: ${APP_NAME}-secret
                  key: POSTGRES_PASSWORD
---
apiVersion: v1
kind: Service
metadata:
  name: ${APP_NAME}
spec:
  selector:
    app: ${APP_NAME}
  ports:
    - port: ${POSTGRES_PORT}
      targetPort: 5432
      protocol: TCP
YAML

echo "Kubernetes deployment '${APP_NAME}' (Postgres ${POSTGRES_VERSION}) applied in namespace '${NAMESPACE}'."

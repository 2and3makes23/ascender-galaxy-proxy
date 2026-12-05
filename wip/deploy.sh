#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="ascender"
IMAGE="ghcr.io/ctrliq/ascender-galaxy-proxy:1.0.3"
LB_HOSTNAME="${LB_HOSTNAME:-galaxy-proxy.example.com}"

# Create namespace
oc new-project "$NAMESPACE"

# Apply ConfigMap, PVC, Deployment, Service
for f in 01-configmap.yaml 02-pvc.yaml 03-deployment.yaml 04-service.yaml; do
  oc apply -f "$f" -n "$NAMESPACE"
done

# Wait for deployment Ready
oc wait deployment/ascender-galaxy-proxy -n "$NAMESPACE" \
  --for=condition=Available --timeout=300s

# Health check through the LoadBalancer (HTTPS handled by LB)
until curl -s -o /dev/null -w "%{http_code}" "http://${LB_HOSTNAME}/healthz" | grep -q "200"; do
  echo "Waiting for proxy at http://${LB_HOSTNAME}/healthz..."
  sleep 5
done

echo "Proxy available at https://${LB_HOSTNAME}"

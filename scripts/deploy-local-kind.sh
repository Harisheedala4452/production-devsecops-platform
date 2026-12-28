#!/usr/bin/env bash
# Free local Kubernetes deploy (kind) — no AWS, no charges.
# Prereqs on YOUR machine: Docker, kind, kubectl.
#   kind: https://kind.sigs.k8s.io/docs/user/quick-start/#installation
set -euo pipefail
cd "$(dirname "$0")/.."
CLUSTER="${CLUSTER:-platform-local}"
IMAGE="production-devsecops-platform:1.0.0"

command -v docker >/dev/null || { echo "Docker not found"; exit 1; }
command -v kind   >/dev/null || { echo "kind not found"; exit 1; }
command -v kubectl >/dev/null || { echo "kubectl not found"; exit 1; }

docker build -t "$IMAGE" .
kind get clusters | grep -qx "$CLUSTER" || kind create cluster --name "$CLUSTER"
kind load docker-image "$IMAGE" --name "$CLUSTER"

# Local subset only: skip k8s/ingress.yaml (AWS ALB annotations) and hpa.yaml
# (needs metrics-server; add it later if you want autoscaling locally).
kubectl apply -f k8s/namespace.yaml -f k8s/configmap.yaml \
              -f k8s/deployment.yaml -f k8s/service.yaml
kubectl -n production rollout status deployment/platform --timeout=120s
kubectl -n production get pods,svc -o wide

echo "Port-forwarding svc/platform 8080 -> 80 (Ctrl-C to stop)"
echo "Then: curl localhost:8080/health ; curl localhost:8080/metrics"
kubectl -n production port-forward svc/platform 8080:80
# Teardown: kind delete cluster --name "$CLUSTER"

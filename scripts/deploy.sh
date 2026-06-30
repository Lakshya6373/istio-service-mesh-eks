#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../terraform"

echo "[deploy] Initializing Terraform..."
terraform init

echo "[deploy] Deploying Istio..."
terraform apply -auto-approve

echo "[deploy] Waiting for istiod..."
kubectl wait --for=condition=Ready pods -l app=istiod -n istio-system --timeout=120s

echo "[deploy] Enabling sidecar injection on default namespace..."
kubectl label namespace default istio-injection=enabled --overwrite

echo ""
echo "Istio deployed successfully."
echo "  Kiali: kubectl port-forward svc/kiali 20001:20001 -n istio-system"
echo "  Run demo: ./scripts/demo.sh"

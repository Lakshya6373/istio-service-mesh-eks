#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../terraform"

echo "[destroy] Removing sample apps..."
kubectl delete namespace sample-mesh --ignore-not-found

echo "[destroy] Removing sidecar injection label..."
kubectl label namespace default istio-injection- 2>/dev/null || true

echo "[destroy] Destroying Terraform resources..."
terraform destroy -auto-approve

echo "[destroy] Istio removed."

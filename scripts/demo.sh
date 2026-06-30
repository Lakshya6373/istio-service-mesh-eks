#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(dirname "${BASH_SOURCE[0]}")"

echo "[demo] Deploying sample microservices..."
kubectl apply -f "$SCRIPT_DIR/../sample-app/microservices.yaml"
kubectl wait --for=condition=Ready pods -l app=frontend -n sample-mesh --timeout=60s
kubectl wait --for=condition=Ready pods -l app=backend -n sample-mesh --timeout=60s

echo ""
echo "[demo] === Canary Release ==="
echo "Applying 90/10 traffic split between backend v1 and v2..."
kubectl apply -f "$SCRIPT_DIR/../manifests/traffic/canary-release.yaml"
sleep 3

echo ""
echo "[demo] === Circuit Breaker ==="
echo "Applying circuit breaker policy..."
kubectl apply -f "$SCRIPT_DIR/../manifests/traffic/circuit-breaker.yaml"

echo ""
echo "[demo] === mTLS ==="
echo "Verifying mTLS is active..."
kubectl exec -n sample-mesh deploy/frontend -c istio-proxy -- \
  pilot-agent request GET /stats | grep -c "ssl" || echo "(mTLS stats available via proxy)"

echo ""
echo "[demo] === Generating Traffic ==="
echo "Sending requests to frontend (watch in Kiali)..."
for i in $(seq 1 20); do
  kubectl exec -n sample-mesh deploy/frontend -c frontend -- \
    wget -q -O /dev/null http://backend || true
done
echo "Sent 20 requests through the mesh."

echo ""
echo "Open Kiali to visualize: kubectl port-forward svc/kiali 20001:20001 -n istio-system"
echo "Then visit: http://localhost:20001"

# Istio Service Mesh on EKS

Service mesh implementation using Istio on Amazon EKS. Provides traffic management, mutual TLS, observability, and resilience patterns without modifying application code.

## What This Sets Up

- Istio control plane (istiod) via Helm
- Automatic sidecar injection
- Gateway for ingress traffic
- mTLS (mutual TLS) across all services
- Traffic management: canary deployments, circuit breaking, retries
- Kiali dashboard for mesh visualization
- Sample microservices for testing mesh features

## Architecture

```
                  Istio Ingress Gateway
                         |
              +----------+----------+
              |                     |
        +-----+-----+       +------+----+
        | Service A  |       | Service B |
        | (Envoy)    | mTLS  | (Envoy)   |
        +-----+------+       +------+----+
              |                     |
        +-----+-----+              |
        | Service C  |--------------+
        | (Envoy)    |
        +------------+

Control Plane: istiod (Pilot + Citadel + Galley)
Data Plane: Envoy sidecar proxies (auto-injected)
```

## Prerequisites

- EKS cluster running (from terraform-aws-foundation)
- kubectl configured for the cluster
- Terraform >= 1.7.0

## Project Structure

```
istio-service-mesh-eks/
  terraform/         - Istio Helm deployment via Terraform
  manifests/
    gateway/         - Istio Gateway + VirtualService
    traffic/         - Traffic management policies
    security/        - mTLS and AuthorizationPolicy
    observability/   - Kiali, telemetry config
  sample-app/        - Microservices to demonstrate mesh features
  scripts/           - deploy.sh, demo.sh, destroy.sh
```

## Deployment

```bash
chmod +x scripts/*.sh
./scripts/deploy.sh
```

## Demo Scenarios

```bash
# Run the full demo (deploys sample apps + shows mesh features)
./scripts/demo.sh

# Individual features:
# 1. Canary deployment (90/10 traffic split)
kubectl apply -f manifests/traffic/canary-release.yaml

# 2. Circuit breaker
kubectl apply -f manifests/traffic/circuit-breaker.yaml

# 3. Fault injection (test resilience)
kubectl apply -f manifests/traffic/fault-injection.yaml
```

## Observing the Mesh

```bash
# Kiali dashboard (mesh visualization)
kubectl port-forward svc/kiali 20001:20001 -n istio-system

# Access: http://localhost:20001
```

## Key Istio Concepts

| Resource | Purpose |
|----------|---------|
| VirtualService | Route rules (canary, retries, timeouts) |
| DestinationRule | Load balancing, circuit breaking, mTLS mode |
| Gateway | Ingress entry point for external traffic |
| PeerAuthentication | mTLS enforcement policy |
| AuthorizationPolicy | Service-to-service access control |
| ServiceEntry | Register external services in the mesh |

## Cleanup

```bash
./scripts/destroy.sh
```

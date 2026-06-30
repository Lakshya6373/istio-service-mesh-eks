output "istio_namespace" {
  value = kubernetes_namespace.istio_system.metadata[0].name
}

output "istiod_status" {
  value = helm_release.istiod.status
}

output "gateway_status" {
  value = helm_release.istio_gateway.status
}

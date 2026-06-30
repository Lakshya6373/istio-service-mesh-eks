resource "kubernetes_namespace" "istio_system" {
  metadata {
    name = var.istio_namespace
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }
}

# Istio Base (CRDs)
resource "helm_release" "istio_base" {
  name       = "istio-base"
  namespace  = kubernetes_namespace.istio_system.metadata[0].name
  repository = "https://istio-release.storage.googleapis.com/charts"
  chart      = "base"
  version    = var.istio_version
  wait       = true
  timeout    = 300
}

# Istiod (control plane)
resource "helm_release" "istiod" {
  name       = "istiod"
  namespace  = kubernetes_namespace.istio_system.metadata[0].name
  repository = "https://istio-release.storage.googleapis.com/charts"
  chart      = "istiod"
  version    = var.istio_version
  wait       = true
  timeout    = 300

  values = [file("${path.module}/values/istiod.yaml")]

  depends_on = [helm_release.istio_base]
}

# Istio Ingress Gateway
resource "helm_release" "istio_gateway" {
  name       = "istio-ingressgateway"
  namespace  = kubernetes_namespace.istio_system.metadata[0].name
  repository = "https://istio-release.storage.googleapis.com/charts"
  chart      = "gateway"
  version    = var.istio_version
  wait       = true
  timeout    = 300

  values = [file("${path.module}/values/gateway.yaml")]

  depends_on = [helm_release.istiod]
}

# Kiali (mesh observability dashboard)
resource "helm_release" "kiali" {
  count      = var.kiali_enabled ? 1 : 0
  name       = "kiali"
  namespace  = kubernetes_namespace.istio_system.metadata[0].name
  repository = "https://kiali.org/helm-charts"
  chart      = "kiali-server"
  version    = "1.86.0"
  wait       = true
  timeout    = 300

  set {
    name  = "auth.strategy"
    value = "anonymous"
  }

  set {
    name  = "deployment.resources.requests.cpu"
    value = "50m"
  }

  set {
    name  = "deployment.resources.requests.memory"
    value = "128Mi"
  }

  depends_on = [helm_release.istiod]
}

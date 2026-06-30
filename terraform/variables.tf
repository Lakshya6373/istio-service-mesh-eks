variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "devops-lab"
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "istio_namespace" {
  description = "Namespace for Istio control plane"
  type        = string
  default     = "istio-system"
}

variable "istio_version" {
  description = "Istio Helm chart version"
  type        = string
  default     = "1.22.0"
}

variable "kiali_enabled" {
  description = "Deploy Kiali dashboard"
  type        = bool
  default     = true
}

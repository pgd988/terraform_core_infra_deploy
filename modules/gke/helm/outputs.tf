output "argocd_deployed" {
  description = "Whether the ArgoCD Helm release is enabled."
  value       = var.enable_helm && var.enable_argocd
}

output "otel_collector_deployed" {
  description = "Whether the OpenTelemetry Collector submodule is enabled."
  value       = var.enable_helm && var.enable_otel_collector
}

output "app_namespace" {
  description = "Created application namespace."
  value       = var.enable_internals ? kubernetes_namespace_v1.app_ns[0].metadata[0].name : null
}

output "argocd_namespace" {
  description = "Created ArgoCD namespace."
  value       = var.enable_internals && var.enable_argocd ? kubernetes_namespace_v1.argocd_ns[0].metadata[0].name : null
}

output "argo_rollouts_namespace" {
  description = "Created Argo Rollouts namespace."
  value       = var.enable_internals && var.enable_argocd ? kubernetes_namespace_v1.argo_rollouts_ns[0].metadata[0].name : null
}

output "argocd_secret_ready" {
  description = "Whether the ArgoCD Git repository credentials Kubernetes secret was created."
  value       = var.enable_internals && var.enable_argocd && var.argocd_ssh_key_ready
}

output "argocd_oauth_secret_ready" {
  description = "Whether the ArgoCD OAuth client secret Kubernetes secret was created."
  value       = var.enable_internals && var.enable_argocd && var.argocd_oauth_ready
}

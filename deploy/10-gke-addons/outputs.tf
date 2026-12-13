output "app_namespace" {
  description = "Created application namespace."
  value       = module.gke_internals.app_namespace
}

output "argocd_namespace" {
  description = "Created ArgoCD namespace."
  value       = module.gke_internals.argocd_namespace
}

output "argocd_secrets_sa_email" {
  description = "Least-privilege GCP Service Account email used by ArgoCD pods for Secret Manager CSI."
  value       = module.gke_internals.argocd_secrets_sa_email
}

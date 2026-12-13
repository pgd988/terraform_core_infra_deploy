output "app_namespace" {
  description = "Created application namespace."
  value       = module.gke_internals.app_namespace
}

output "argocd_namespace" {
  description = "Created ArgoCD namespace."
  value       = module.gke_internals.argocd_namespace
}

output "argocd_secrets_sa_email" {
  description = "Least-privilege GCP Service Account email used by External Secrets Operator for ArgoCD."
  value       = module.gke_internals.argocd_secrets_sa_email
}

output "argocd_external_secrets_ksa_name" {
  description = "Annotated Kubernetes Service Account in argocd namespace used by ESO SecretStore."
  value       = module.gke_internals.argocd_external_secrets_ksa_name
}

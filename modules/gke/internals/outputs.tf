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

output "argocd_secrets_sa_email" {
  description = "Least-privilege GCP Service Account email for External Secrets Operator ArgoCD sync."
  value       = var.enable_argocd ? google_service_account.argocd_secrets_sa[0].email : null
}

output "argocd_external_secrets_ksa_name" {
  description = "Annotated Kubernetes Service Account in argocd namespace used by ESO SecretStore."
  value       = var.enable_internals && var.enable_argocd ? kubernetes_service_account_v1.argocd_external_secrets[0].metadata[0].name : null
}

output "argocd_ssh_secret_id" {
  description = "Secret Manager secret ID for the ArgoCD Git SSH private key."
  value       = var.enable_argocd ? google_secret_manager_secret.argocd_ssh_key[0].secret_id : null
}

output "argocd_oauth_secret_id" {
  description = "Secret Manager secret ID for the ArgoCD OAuth client secret."
  value       = var.enable_argocd && var.enable_argocd_oauth ? google_secret_manager_secret.argocd_oauth_client_secret[0].secret_id : null
}

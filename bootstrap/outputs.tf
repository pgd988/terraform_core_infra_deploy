output "state_bucket_name" {
  description = "The name of the created Terraform state GCS bucket."
  value       = google_storage_bucket.state_bucket.name
}

output "state_bucket_url" {
  description = "The gs:// URL of the created Terraform state GCS bucket."
  value       = google_storage_bucket.state_bucket.url
}

output "terraform_admin_sa_email" {
  description = "Email of the Terraform Administrator Service Account (used as TERRAFORM_ADMIN_SA)."
  value       = google_service_account.terraform_admin.email
}

output "github_actions_tf_sa_email" {
  description = "Email of the GitHub Actions WIF Terraform Service Account (used as GITHUB_ACTIONS_WIF_SA)."
  value       = google_service_account.github_actions_tf.email
}

output "github_ar_builder_sa_email" {
  description = "Email of the GitHub Actions Artifact Registry Docker Builder Service Account."
  value       = google_service_account.github_ar_builder.email
}

output "github_firebase_deploy_sa_email" {
  description = "Email of the optional GitHub Actions Firebase Deploy Service Account."
  value       = var.enable_firebase_ci_sa ? google_service_account.github_firebase_deploy[0].email : null
}

output "workload_identity_pool_name" {
  description = "Full resource name of the GitHub Actions Workload Identity Pool."
  value       = module.github_identity.pool_name
}

output "workload_identity_provider" {
  description = "Full resource name of the GitHub Actions Workload Identity Provider (used as GCP_WIF_PROVIDER)."
  value       = module.github_identity.provider_name
}

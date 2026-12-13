output "pool_id" {
  description = "The ID of the GitHub Actions Workload Identity Pool."
  value       = google_iam_workload_identity_pool.github_pool.workload_identity_pool_id
}

output "pool_name" {
  description = "The full resource name of the GitHub Actions Workload Identity Pool."
  value       = google_iam_workload_identity_pool.github_pool.name
}

output "provider_name" {
  description = "The full resource name of the GitHub Actions Workload Identity Provider."
  value       = google_iam_workload_identity_pool_provider.github_provider.name
}

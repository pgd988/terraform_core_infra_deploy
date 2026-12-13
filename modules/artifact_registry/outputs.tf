output "repository_id" {
  description = "Full resource ID of the Artifact Registry repository."
  value       = google_artifact_registry_repository.repo.id
}

output "repository_name" {
  description = "Short repository ID."
  value       = google_artifact_registry_repository.repo.repository_id
}

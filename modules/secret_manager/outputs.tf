output "secrets" {
  description = "Map of created google_secret_manager_secret resources."
  value       = google_secret_manager_secret.secret
}

output "secret_ids" {
  description = "Sorted list of created secret IDs."
  value       = sort([for s in google_secret_manager_secret.secret : s.secret_id])
}

output "secret_names" {
  description = "Map of secret ID to full GCP resource name."
  value       = { for id, s in google_secret_manager_secret.secret : id => s.name }
}

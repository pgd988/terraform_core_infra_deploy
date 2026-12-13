output "enabled_apis" {
  description = "Sorted list of GCP APIs enabled by this module."
  value       = sort(keys(google_project_service.services))
}

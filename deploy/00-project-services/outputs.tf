output "enabled_apis" {
  description = "List of enabled GCP APIs."
  value       = module.project_services.enabled_apis
}

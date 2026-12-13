output "perimeter_name" {
  description = "Resource name of the VPC Service Perimeter."
  value       = google_access_context_manager_service_perimeter.perimeter.name
}

output "access_level_name" {
  description = "Resource name of the developer Access Level, if created."
  value       = length(google_access_context_manager_access_level.developer_access) > 0 ? google_access_context_manager_access_level.developer_access[0].name : null
}

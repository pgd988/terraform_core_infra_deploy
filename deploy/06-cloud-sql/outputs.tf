output "primary_instance_name" {
  description = "Cloud SQL primary instance name."
  value       = var.enable_postgres ? module.postgres[0].primary_instance_name : null
}

output "primary_instance_ip_address" {
  description = "Cloud SQL private IP address."
  value       = var.enable_postgres ? module.postgres[0].primary_instance_ip_address : null
}

output "primary_instance_connection_name" {
  description = "Cloud SQL connection name."
  value       = var.enable_postgres ? module.postgres[0].primary_instance_connection_name : null
}

output "primary_instance_name" {
  description = "Name of the primary Cloud SQL instance."
  value       = google_sql_database_instance.primary.name
}

output "primary_instance_ip_address" {
  description = "Private IP address of the primary Cloud SQL instance."
  value       = google_sql_database_instance.primary.private_ip_address
}

output "primary_instance_connection_name" {
  description = "Connection name (<project>:<region>:<instance>) of the primary instance."
  value       = google_sql_database_instance.primary.connection_name
}

output "replica_instance_name" {
  description = "Name of the read replica instance (if enabled)."
  value       = var.enable_replica ? google_sql_database_instance.replica[0].name : null
}

output "replica_instance_ip_address" {
  description = "Private IP address of the read replica instance (if enabled)."
  value       = var.enable_replica ? google_sql_database_instance.replica[0].private_ip_address : null
}

output "replica_instance_connection_name" {
  description = "Connection name of the read replica instance (if enabled)."
  value       = var.enable_replica ? google_sql_database_instance.replica[0].connection_name : null
}

output "iam_service_account_users" {
  description = "Registered IAM service account DB usernames."
  value       = sort([for u in google_sql_user.iam_sa_users : u.name])
}

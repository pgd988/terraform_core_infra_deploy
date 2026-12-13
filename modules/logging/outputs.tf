output "default_log_bucket_id" {
  description = "Resource ID of the managed _Default logging bucket."
  value       = google_logging_project_bucket_config.default_bucket.id
}

output "active_log_exclusions" {
  description = "Map of active log exclusion names to their filter expressions."
  value       = { for k, v in google_logging_project_exclusion.exclusions : k => v.filter }
}

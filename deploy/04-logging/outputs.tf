output "default_log_bucket_id" {
  description = "Managed _Default Cloud Logging bucket ID."
  value       = module.logging.default_log_bucket_id
}

output "active_log_exclusions" {
  description = "Map of active log exclusion names to filters."
  value       = module.logging.active_log_exclusions
}

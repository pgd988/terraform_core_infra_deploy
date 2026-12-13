output "default_log_bucket_id" {
  description = "Resource ID of the managed _Default logging bucket."
  value       = google_logging_project_bucket_config.default_bucket.id
}

output "active_log_exclusions" {
  description = "Map of active log exclusion names to their filter expressions."
  value       = { for k, v in google_logging_project_exclusion.exclusions : k => v.filter }
}

output "audit_archive_bucket_name" {
  description = "Name of the cold GCS audit-log archive bucket (if enabled)."
  value       = var.enable_audit_archive_sink ? google_storage_bucket.audit_archive[0].name : null
}

output "audit_archive_sink_writer_identity" {
  description = "Unique writer identity of the cold audit-log archive sink (if enabled)."
  value       = var.enable_audit_archive_sink ? google_logging_project_sink.audit_archive[0].writer_identity : null
}

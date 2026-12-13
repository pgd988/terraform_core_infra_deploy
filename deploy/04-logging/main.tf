module "logging" {
  source = "../../modules/logging"

  project_id                                = var.project_id
  log_bucket_location                       = var.log_bucket_location
  log_bucket_retention_days                 = var.log_bucket_retention_days
  log_exclusions                            = var.log_exclusions
  enable_audit_archive_sink                 = var.enable_audit_archive_sink
  audit_archive_bucket_name                 = var.audit_archive_bucket_name
  audit_archive_bucket_location             = var.audit_archive_bucket_location
  audit_archive_storage_class               = var.audit_archive_storage_class
  audit_archive_retention_days              = var.audit_archive_retention_days
  exclude_archived_data_access_from_default = var.exclude_archived_data_access_from_default
}

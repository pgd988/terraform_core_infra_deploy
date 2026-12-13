module "logging" {
  source = "../../modules/logging"

  project_id                = var.project_id
  log_bucket_location       = var.log_bucket_location
  log_bucket_retention_days = var.log_bucket_retention_days
  log_exclusions            = var.log_exclusions
}

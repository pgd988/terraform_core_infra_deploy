resource "google_logging_project_bucket_config" "default_bucket" {
  project        = startswith(var.project_id, "projects/") ? var.project_id : "projects/${var.project_id}"
  location       = var.log_bucket_location
  bucket_id      = "_Default"
  retention_days = var.log_bucket_retention_days
  description    = "Default logging bucket managed by Terraform for log storage and retention control."

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [project]
  }
}

locals {
  default_exclusions = {
    "exclude-gke-verbose-logs" = {
      description = "Exclude GKE container DEBUG/INFO logs to reduce ingestion volume and cost"
      filter      = "resource.type=\"k8s_container\" AND severity<=INFO"
      disabled    = false
    }
    "exclude-loadbalancer-healthchecks" = {
      description = "Exclude HTTP 200 OK load balancer health checks to minimize noise"
      filter      = "resource.type=\"http_load_balancer\" AND httpRequest.status=200"
      disabled    = false
    }
    "exclude-compute-verbose" = {
      description = "Exclude Compute Engine VM logs below WARNING severity"
      filter      = "resource.type=\"gce_instance\" AND severity<WARNING"
      disabled    = false
    }
  }

  archive_data_access_exclusion = var.enable_audit_archive_sink && var.exclude_archived_data_access_from_default ? {
    "exclude-archived-data-access-audit" = {
      description = "Exclude Data Access audit logs from _Default ingestion once routed to the cold GCS audit archive sink"
      filter      = "logName:\"cloudaudit.googleapis.com%2Fdata_access\""
      disabled    = false
    }
  } : {}

  all_exclusions = merge(local.default_exclusions, local.archive_data_access_exclusion, var.log_exclusions)

  clean_project_id          = trimprefix(var.project_id, "projects/")
  audit_archive_bucket_name = coalesce(var.audit_archive_bucket_name, "${local.clean_project_id}-audit-log-archive")
}

resource "google_logging_project_exclusion" "exclusions" {
  for_each    = local.all_exclusions
  name        = each.key
  project     = local.clean_project_id
  description = each.value.description
  filter      = each.value.filter
  disabled    = lookup(each.value, "disabled", false)
}

# ==============================================================================
# Optional Cold GCS Audit-Log Archive Sink (SOC2 Long-Term FinOps Archival)
# ==============================================================================

resource "google_storage_bucket" "audit_archive" {
  count = var.enable_audit_archive_sink ? 1 : 0

  project                     = local.clean_project_id
  name                        = local.audit_archive_bucket_name
  location                    = var.audit_archive_bucket_location
  storage_class               = var.audit_archive_storage_class
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false

  # Note: GCS prohibits object versioning on buckets with a retention_policy;
  # soft_delete_policy provides 7-day accidental deletion recovery alongside retention_policy.
  soft_delete_policy {
    retention_duration_seconds = 604800
  }

  retention_policy {
    retention_period = var.audit_archive_retention_days * 86400
  }

  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      age = var.audit_archive_retention_days + 1
    }
  }
}

resource "google_logging_project_sink" "audit_archive" {
  count = var.enable_audit_archive_sink ? 1 : 0

  project                = local.clean_project_id
  name                   = "soc2-audit-log-archive-sink"
  destination            = "storage.googleapis.com/${google_storage_bucket.audit_archive[0].name}"
  filter                 = var.audit_archive_filter
  unique_writer_identity = true
}

resource "google_storage_bucket_iam_member" "audit_archive_writer" {
  count = var.enable_audit_archive_sink ? 1 : 0

  bucket = google_storage_bucket.audit_archive[0].name
  role   = "roles/storage.objectCreator"
  member = google_logging_project_sink.audit_archive[0].writer_identity
}

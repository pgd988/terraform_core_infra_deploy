# ==============================================================================
# SOC2 Compliance Module
# Enforces Cloud Audit Logging baselines (ADMIN_READ, DATA_READ, DATA_WRITE).
#
# To layer the official Google Cloud SOC2 Organization Policy Blueprint on top,
# instantiate the pinned release tag in your security layer:
#   source = "github.com/GoogleCloudPlatform/gcp-hardening-toolkit//blueprints/gcp-compliance-soc2?ref=v2026.06.17-ab723cc"
# ==============================================================================

resource "google_project_iam_audit_config" "project_audit_config" {
  count   = var.enable_project_audit_logs ? 1 : 0
  project = var.project_id
  service = "allServices"

  audit_log_config {
    log_type = "ADMIN_READ"
  }

  audit_log_config {
    log_type = "DATA_READ"
  }

  audit_log_config {
    log_type = "DATA_WRITE"
  }
}

resource "google_organization_iam_audit_config" "org_audit_config" {
  count   = var.org_id != null && var.org_id != "" ? 1 : 0
  org_id  = var.org_id
  service = "allServices"

  audit_log_config {
    log_type = "ADMIN_READ"
  }

  audit_log_config {
    log_type = "DATA_READ"
  }

  audit_log_config {
    log_type = "DATA_WRITE"
  }
}

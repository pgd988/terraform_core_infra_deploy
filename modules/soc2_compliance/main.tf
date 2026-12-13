# ==============================================================================
# SOC2 Compliance Module
# Enforces Cloud Audit Logging baselines (ADMIN_READ, DATA_WRITE, and optional
# DATA_READ) scoped to configurable services with per-log-type exemptions to
# avoid runaway Cloud Logging spend from noisy telemetry/system identities.
#
# To layer the official Google Cloud SOC2 Organization Policy Blueprint on top,
# instantiate the pinned release tag in your security layer:
#   source = "github.com/GoogleCloudPlatform/gcp-hardening-toolkit//blueprints/gcp-compliance-soc2?ref=v2026.06.17-ab723cc"
# ==============================================================================

locals {
  audit_log_configs = concat(
    [
      {
        log_type         = "ADMIN_READ"
        exempted_members = var.admin_read_exempted_members
      },
      {
        log_type         = "DATA_WRITE"
        exempted_members = var.data_write_exempted_members
      }
    ],
    var.enable_data_read_audit_logs ? [
      {
        log_type         = "DATA_READ"
        exempted_members = var.data_read_exempted_members
      }
    ] : []
  )
}

resource "google_project_iam_audit_config" "project_audit_config" {
  for_each = var.enable_project_audit_logs ? toset(var.audit_log_services) : toset([])

  project = var.project_id
  service = each.value

  dynamic "audit_log_config" {
    for_each = local.audit_log_configs
    content {
      log_type         = audit_log_config.value.log_type
      exempted_members = length(audit_log_config.value.exempted_members) > 0 ? audit_log_config.value.exempted_members : null
    }
  }
}

resource "google_organization_iam_audit_config" "org_audit_config" {
  for_each = var.org_id != null && var.org_id != "" ? toset(var.audit_log_services) : toset([])

  org_id  = var.org_id
  service = each.value

  dynamic "audit_log_config" {
    for_each = local.audit_log_configs
    content {
      log_type         = audit_log_config.value.log_type
      exempted_members = length(audit_log_config.value.exempted_members) > 0 ? audit_log_config.value.exempted_members : null
    }
  }
}

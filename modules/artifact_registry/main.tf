resource "google_artifact_registry_repository" "repo" {
  project       = var.project_id
  location      = var.region
  repository_id = var.repository_id
  description   = var.description
  format        = "DOCKER"
  labels        = var.labels
  kms_key_name  = var.kms_key_name

  vulnerability_scanning_config {
    enablement_config = var.vulnerability_scanning_config
  }

  cleanup_policy_dry_run = false

  docker_config {
    immutable_tags = var.immutable_tags
  }

  dynamic "cleanup_policies" {
    for_each = var.enable_cleanup_policy ? [1] : []
    content {
      id     = "delete-older-versions"
      action = "DELETE"
      condition {
        tag_state = "ANY"
      }
    }
  }

  dynamic "cleanup_policies" {
    for_each = var.enable_cleanup_policy ? [1] : []
    content {
      id     = "keep-latest-versions"
      action = "KEEP"
      most_recent_versions {
        keep_count = var.cleanup_keep_count
      }
    }
  }
}

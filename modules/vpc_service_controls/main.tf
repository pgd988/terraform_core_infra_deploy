locals {
  sanitized_project_id = replace(var.project_id, "-", "_")
  perimeter_name       = "accessPolicies/${var.policy_id}/servicePerimeters/perimeter_${local.sanitized_project_id}"
  access_level_name    = "accessPolicies/${var.policy_id}/accessLevels/developer_access_${local.sanitized_project_id}"
}

resource "google_access_context_manager_access_level" "developer_access" {
  count  = length(var.developer_ip_ranges) > 0 ? 1 : 0
  parent = "accessPolicies/${var.policy_id}"
  name   = local.access_level_name
  title  = "Developer Access for ${var.project_id}"

  basic {
    conditions {
      ip_subnetworks = var.developer_ip_ranges
    }
  }
}

resource "google_access_context_manager_service_perimeter" "perimeter" {
  parent = "accessPolicies/${var.policy_id}"
  name   = local.perimeter_name
  title  = "Perimeter for ${var.project_id}"

  status {
    restricted_services = var.restricted_services
    resources = [
      "projects/${var.project_number}"
    ]

    access_levels = length(var.developer_ip_ranges) > 0 ? [google_access_context_manager_access_level.developer_access[0].name] : []

    vpc_accessible_services {
      enable_restriction = false
    }

    dynamic "ingress_policies" {
      for_each = length(var.developer_iam_members) > 0 ? [1] : []
      content {
        ingress_from {
          identities = var.developer_iam_members
          sources {
            access_level = "*"
          }
        }
        ingress_to {
          operations {
            service_name = "*"
          }
          resources = ["*"]
        }
      }
    }
  }
}

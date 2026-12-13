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

  all_exclusions = merge(local.default_exclusions, var.log_exclusions)
}

resource "google_logging_project_exclusion" "exclusions" {
  for_each    = local.all_exclusions
  name        = each.key
  project     = var.project_id
  description = each.value.description
  filter      = each.value.filter
  disabled    = lookup(each.value, "disabled", false)
}

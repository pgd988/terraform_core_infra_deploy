variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "Default GCP region."
  type        = string
  default     = "europe-west1"
}

variable "service_accounts" {
  description = "Simple list of Service Account IDs to provision."
  type        = list(string)
  default     = []
}

variable "service_account_roles" {
  description = "Map of Service Account ID => list of project IAM roles."
  type        = map(list(string))
  default     = {}
}

variable "service_accounts_with_roles" {
  description = "Detailed Service Account configs with display_name, roles, and Workload Identity bindings."
  type = map(object({
    display_name            = optional(string)
    description             = optional(string)
    roles                   = optional(list(string), [])
    workload_identity_users = optional(list(string), [])
  }))
  default = {
    gke-node-sa = {
      display_name = "GKE Node Pool Least-Privilege SA"
      description  = "Dedicated Service Account for GKE worker nodes (replaces default Compute SA)"
      roles = [
        "roles/artifactregistry.reader",
        "roles/logging.logWriter",
        "roles/monitoring.metricWriter",
        "roles/monitoring.viewer",
        "roles/stackdriver.resourceMetadata.writer"
      ]
    }
    vm-workload-sa = {
      display_name = "Compute VM Least-Privilege SA"
      description  = "Dedicated Service Account for Compute Engine VMs (replaces default Compute SA)"
      roles = [
        "roles/logging.logWriter",
        "roles/monitoring.metricWriter",
        "roles/stackdriver.resourceMetadata.writer"
      ]
    }
  }
}

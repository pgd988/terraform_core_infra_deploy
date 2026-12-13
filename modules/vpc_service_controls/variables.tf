variable "policy_id" {
  description = "Access Context Manager Access Policy ID (numeric ID from org_policies module)."
  type        = string

  validation {
    condition     = var.policy_id != null && var.policy_id != ""
    error_message = "Access Context Manager Access Policy ID is required when VPC Service Controls is enabled."
  }
}

variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "project_number" {
  description = "The numeric GCP project number."
  type        = string
}

variable "restricted_services" {
  description = "List of GCP APIs protected by the VPC Service Perimeter."
  type        = list(string)
  default = [
    "storage.googleapis.com",
    "bigquery.googleapis.com",
    "sqladmin.googleapis.com"
  ]
}

variable "developer_ip_ranges" {
  description = "Optional CIDR ranges granted external developer access via an Access Level."
  type        = list(string)
  default     = []
}

variable "developer_iam_members" {
  description = "Optional IAM identities (e.g., user:alice@example.com, group:devs@example.com) allowed via Ingress Policy."
  type        = list(string)
  default     = []
}

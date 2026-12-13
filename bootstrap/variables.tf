variable "project_id" {
  description = "The GCP project ID where the Terraform state bucket and CI/CD Service Accounts will be created."
  type        = string
}

variable "org_id" {
  description = "Optional GCP organization ID (leave null for project-scoped bootstrap)."
  type        = string
  default     = null
}

variable "billing_account_id" {
  description = "Optional GCP billing account ID (format: XXXXXX-XXXXXX-XXXXXX) for budget and cost management permissions."
  type        = string
  default     = null
  sensitive   = true
}

variable "region" {
  description = "The GCP region for the Terraform remote state bucket."
  type        = string
  default     = "europe-west1"
}

variable "bucket_name" {
  description = "Globally unique name for the Terraform remote state GCS bucket."
  type        = string
}

variable "github_owner" {
  description = "GitHub organization or username (e.g., 'your-org') trusted by Workload Identity Federation."
  type        = string
}

variable "github_owner_id" {
  description = "Optional numeric GitHub organization/user ID for rename-proof OIDC attribute condition enforcement."
  type        = string
  default     = null
}

variable "github_infra_repo" {
  description = "GitHub infrastructure repository in 'owner/repo' format (e.g., 'your-org/terraform-core-infra-deploy') allowed to assume the Terraform CI Service Account."
  type        = string
}

variable "enable_firebase_ci_sa" {
  description = "Whether to create an optional GitHub Actions Service Account for Firebase App Distribution and Test Lab workflows."
  type        = bool
  default     = false
}

variable "cloud_sql_instance_name" {
  description = "Optional Cloud SQL instance name for scoping Firebase CI Cloud SQL IAM bindings when enable_firebase_ci_sa is true."
  type        = string
  default     = "core-db"
}

variable "tf_admin_project_roles" {
  description = "List of project-level IAM roles granted to the terraform-admin Service Account."
  type        = list(string)
  default = [
    "roles/artifactregistry.admin",
    "roles/cloudfunctions.admin",
    "roles/cloudkms.admin",
    "roles/cloudsql.admin",
    "roles/compute.admin",
    "roles/container.admin",
    "roles/firebase.admin",
    "roles/iam.serviceAccountAdmin",
    "roles/iam.serviceAccountUser",
    "roles/logging.admin",
    "roles/monitoring.admin",
    "roles/redis.admin",
    "roles/resourcemanager.projectIamAdmin",
    "roles/run.admin",
    "roles/secretmanager.admin",
    "roles/servicenetworking.networksAdmin",
    "roles/serviceusage.serviceUsageAdmin",
    "roles/storage.admin"
  ]
}

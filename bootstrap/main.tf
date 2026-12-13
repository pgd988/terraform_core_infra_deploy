locals {
  # Sanitize HTTPS/SSH URLs or git paths to clean 'owner/repo' and 'owner' slugs
  sanitized_infra_repo = trim(replace(replace(var.github_infra_repo, "/^(https?://[^/]+/|git@[^:]+:)/", ""), "/\\.git$/", ""), "/")
  sanitized_owner      = trim(replace(replace(var.github_owner, "/^(https?://[^/]+/|git@[^:]+:)/", ""), "/\\.git$/", ""), "/")

  # Infrastructure CI SA WIF member: strictly scoped to the infrastructure repository
  wif_infra_member = "principalSet://iam.googleapis.com/${module.github_identity.pool_name}/attribute.repository/${local.sanitized_infra_repo}"

  # Application CI SA WIF member: scoped to repositories under the trusted GitHub owner/org
  wif_apps_member = "principalSet://iam.googleapis.com/${module.github_identity.pool_name}/attribute.repository_owner/${local.sanitized_owner}"
}

# ==============================================================================
# BOOTSTRAP GCS STATE BUCKET CONFIGURATION
# ==============================================================================
resource "google_storage_bucket" "state_bucket" {
  project                     = var.project_id
  name                        = var.bucket_name
  location                    = var.region
  force_destroy               = false
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }

  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      num_newer_versions = 10
      with_state         = "ARCHIVED"
    }
  }

  soft_delete_policy {
    retention_duration_seconds = 604800
  }

  labels = {
    managed-by = "terraform"
    purpose    = "terraform-state"
  }

  lifecycle {
    prevent_destroy = true
  }
}

# ==============================================================================
# MAIN TERRAFORM ADMINISTRATOR SERVICE ACCOUNT
# ==============================================================================
resource "google_service_account" "terraform_admin" {
  project      = var.project_id
  account_id   = "terraform-admin"
  display_name = "Terraform Administrator SA"
  description  = "Service Account impersonated during Terraform apply to provision GCP infrastructure"
}

resource "google_project_iam_member" "tf_admin_project" {
  for_each = toset(var.tf_admin_project_roles)
  project  = var.project_id
  role     = each.value
  member   = "serviceAccount:${google_service_account.terraform_admin.email}"
}

resource "google_billing_account_iam_member" "tf_admin_billing" {
  count              = var.billing_account_id != null && var.billing_account_id != "" ? 1 : 0
  billing_account_id = var.billing_account_id
  role               = "roles/billing.costsManager"
  member             = "serviceAccount:${google_service_account.terraform_admin.email}"
}

# ==============================================================================
# GITHUB ACTIONS WORKLOAD IDENTITY FEDERATION (KEYLESS OIDC)
# ==============================================================================
module "github_identity" {
  source = "../modules/github_identity"

  project_id          = var.project_id
  github_owner        = local.sanitized_owner
  github_owner_id     = var.github_owner_id
  github_repositories = [local.sanitized_infra_repo]
}

# ==============================================================================
# GITHUB ACTIONS TERRAFORM CI SERVICE ACCOUNT (LEAST-PRIVILEGE WIF ENTRYPOINT)
# ==============================================================================
resource "google_service_account" "github_actions_tf" {
  project      = var.project_id
  account_id   = "github-actions-tf"
  display_name = "GitHub Actions Terraform SA"
  description  = "Service Account assumed by GitHub Actions via WIF for remote state access and terraform-admin impersonation"
}

# Allow GitHub Actions SA to read/write the Terraform state bucket
resource "google_storage_bucket_iam_member" "github_actions_state_admin" {
  bucket = google_storage_bucket.state_bucket.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.github_actions_tf.email}"
}

# Two-tier impersonation: allow github-actions-tf to mint short-lived tokens for terraform-admin
resource "google_service_account_iam_member" "github_actions_impersonate_tf_admin" {
  service_account_id = google_service_account.terraform_admin.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = "serviceAccount:${google_service_account.github_actions_tf.email}"
}

# Bind strictly to the designated infrastructure repository
resource "google_service_account_iam_member" "github_actions_tf_wif_binding" {
  service_account_id = google_service_account.github_actions_tf.name
  role               = "roles/iam.workloadIdentityUser"
  member             = local.wif_infra_member
}

# ==============================================================================
# ARTIFACT REGISTRY DOCKER BUILDER SERVICE ACCOUNT (APPLICATION CI/CD)
# ==============================================================================
resource "google_service_account" "github_ar_builder" {
  project      = var.project_id
  account_id   = "github-ar-builder"
  display_name = "GitHub Actions AR Docker Builder SA"
  description  = "Service Account used by GitHub Actions application workflows to push images to Artifact Registry"
}

resource "google_project_iam_member" "github_ar_builder_writer" {
  project = var.project_id
  role    = "roles/artifactregistry.writer"
  member  = "serviceAccount:${google_service_account.github_ar_builder.email}"
}

resource "google_project_iam_member" "github_ar_builder_occurrences_viewer" {
  project = var.project_id
  role    = "roles/containeranalysis.occurrences.viewer"
  member  = "serviceAccount:${google_service_account.github_ar_builder.email}"
}

resource "google_service_account_iam_member" "github_ar_builder_wif_binding" {
  service_account_id = google_service_account.github_ar_builder.name
  role               = "roles/iam.workloadIdentityUser"
  member             = local.wif_apps_member
}

# ==============================================================================
# OPTIONAL FIREBASE CI/CD SERVICE ACCOUNT (MOBILE WORKFLOWS)
# ==============================================================================
resource "google_service_account" "github_firebase_deploy" {
  count        = var.enable_firebase_ci_sa ? 1 : 0
  project      = var.project_id
  account_id   = "github-firebase-deploy"
  display_name = "GitHub Actions Firebase Deploy SA"
  description  = "Optional Service Account for Firebase App Distribution and Test Lab workflows"
}

resource "google_project_iam_member" "github_firebase_distro_admin" {
  count   = var.enable_firebase_ci_sa ? 1 : 0
  project = var.project_id
  role    = "roles/firebaseappdistro.admin"
  member  = "serviceAccount:${google_service_account.github_firebase_deploy[0].email}"
}

resource "google_project_iam_member" "github_firebase_test_lab_admin" {
  count   = var.enable_firebase_ci_sa ? 1 : 0
  project = var.project_id
  role    = "roles/cloudtestservice.testAdmin"
  member  = "serviceAccount:${google_service_account.github_firebase_deploy[0].email}"
}

resource "google_project_iam_member" "github_firebase_analytics_viewer" {
  count   = var.enable_firebase_ci_sa ? 1 : 0
  project = var.project_id
  role    = "roles/firebase.analyticsViewer"
  member  = "serviceAccount:${google_service_account.github_firebase_deploy[0].email}"
}

resource "google_project_iam_member" "github_firebase_service_usage_consumer" {
  count   = var.enable_firebase_ci_sa ? 1 : 0
  project = var.project_id
  role    = "roles/serviceusage.serviceUsageConsumer"
  member  = "serviceAccount:${google_service_account.github_firebase_deploy[0].email}"
}

resource "google_service_account_iam_member" "github_firebase_wif_binding" {
  count              = var.enable_firebase_ci_sa ? 1 : 0
  service_account_id = google_service_account.github_firebase_deploy[0].name
  role               = "roles/iam.workloadIdentityUser"
  member             = local.wif_apps_member
}

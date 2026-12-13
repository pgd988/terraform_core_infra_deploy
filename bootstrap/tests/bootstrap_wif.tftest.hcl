mock_provider "google" {}

variables {
  project_id        = "example-project-id"
  region            = "europe-west1"
  bucket_name       = "example-terraform-state-bucket"
  github_owner      = "your-org"
  github_infra_repo = "your-org/terraform_core_infra_deploy"
}

run "verify_state_bucket_security_and_two_tier_wif" {
  command = plan

  assert {
    condition     = google_storage_bucket.state_bucket.uniform_bucket_level_access == true
    error_message = "State bucket must enforce uniform_bucket_level_access."
  }

  assert {
    condition     = google_storage_bucket.state_bucket.public_access_prevention == "enforced"
    error_message = "State bucket must enforce public_access_prevention."
  }

  assert {
    condition     = google_service_account.github_actions_tf.account_id == "github-actions-tf"
    error_message = "GitHub Actions Terraform SA must be provisioned."
  }

  assert {
    condition     = google_service_account_iam_member.github_actions_impersonate_tf_admin.role == "roles/iam.serviceAccountTokenCreator"
    error_message = "github-actions-tf must have TokenCreator role on terraform-admin."
  }

  assert {
    condition     = length(google_service_account.github_firebase_deploy) == 0
    error_message = "Firebase CI SA must be disabled by default."
  }
}

run "verify_optional_firebase_ci_sa_enabled" {
  command = plan

  variables {
    enable_firebase_ci_sa = true
  }

  assert {
    condition     = length(google_service_account.github_firebase_deploy) == 1
    error_message = "Firebase CI SA should be created when enable_firebase_ci_sa is true."
  }
}

run "verify_https_and_ssh_url_sanitization" {
  command = plan

  variables {
    github_owner      = "https://github.com/your-org/"
    github_infra_repo = "git@github.com:your-org/terraform_core_infra_deploy.git"
  }

  assert {
    condition     = endswith(google_service_account_iam_member.github_actions_tf_wif_binding.member, "/attribute.repository/your-org/terraform_core_infra_deploy")
    error_message = "SSH repo URL must sanitize to clean owner/repo slug in WIF binding."
  }

  assert {
    condition     = endswith(google_service_account_iam_member.github_ar_builder_wif_binding.member, "/attribute.repository_owner/your-org")
    error_message = "HTTPS owner URL with trailing slash must sanitize to clean owner slug in WIF binding."
  }
}

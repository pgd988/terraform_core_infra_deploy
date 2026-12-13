mock_provider "google" {}

variables {
  project_id   = "example-project-id"
  github_owner = "your-org"
}

run "verify_github_oidc_issuer_and_owner_condition" {
  command = plan

  assert {
    condition     = google_iam_workload_identity_pool_provider.github_provider.oidc[0].issuer_uri == "https://token.actions.githubusercontent.com"
    error_message = "OIDC issuer must be GitHub Actions token issuer."
  }

  assert {
    condition     = google_iam_workload_identity_pool_provider.github_provider.attribute_condition == "assertion.repository_owner == \"your-org\""
    error_message = "Default attribute_condition must strictly scope to github_owner."
  }
}

run "verify_numeric_owner_id_and_repo_restriction" {
  command = plan

  variables {
    github_owner_id                   = "12345678"
    github_repositories               = ["your-org/terraform_core_infra_deploy"]
    restrict_provider_to_repositories = true
  }

  assert {
    condition     = strcontains(google_iam_workload_identity_pool_provider.github_provider.attribute_condition, "assertion.repository_owner_id == \"12345678\"")
    error_message = "attribute_condition must include immutable numeric github_owner_id when provided."
  }

  assert {
    condition     = strcontains(google_iam_workload_identity_pool_provider.github_provider.attribute_condition, "assertion.repository == \"your-org/terraform_core_infra_deploy\"")
    error_message = "attribute_condition must restrict to specified repositories when restrict_provider_to_repositories is true."
  }
}

run "verify_regex_url_sanitization_for_https_and_ssh" {
  command = plan

  variables {
    github_owner                      = "https://github.com/your-org/"
    github_repositories               = ["https://github.com/your-org/repo-a.git", "git@github.com:your-org/repo-b.git"]
    restrict_provider_to_repositories = true
  }

  assert {
    condition     = strcontains(google_iam_workload_identity_pool_provider.github_provider.attribute_condition, "assertion.repository_owner == \"your-org\"")
    error_message = "github_owner URL must be sanitized via regex delimiters."
  }

  assert {
    condition     = strcontains(google_iam_workload_identity_pool_provider.github_provider.attribute_condition, "assertion.repository == \"your-org/repo-a\"")
    error_message = "HTTPS .git repository URL must sanitize to owner/repo."
  }

  assert {
    condition     = strcontains(google_iam_workload_identity_pool_provider.github_provider.attribute_condition, "assertion.repository == \"your-org/repo-b\"")
    error_message = "SSH .git repository URL must sanitize to owner/repo."
  }
}

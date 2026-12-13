mock_provider "google" {}

variables {
  project_id = "example-project-id"
}

run "verify_empty_secret_containers_and_ttl" {
  command = plan

  variables {
    secrets = [
      "EXAMPLE_DB_PASSWORD",
      "EXAMPLE_API_KEY"
    ]
    secrets_map = {
      EXAMPLE_ROTATING_TOKEN = {
        version_destroy_ttl = "86400s"
        secret_accessors    = ["serviceAccount:app-sa@example-project-id.iam.gserviceaccount.com"]
      }
    }
  }

  assert {
    condition     = contains(keys(google_secret_manager_secret.secret), "EXAMPLE_API_KEY")
    error_message = "EXAMPLE_API_KEY must be created."
  }

  assert {
    condition     = google_secret_manager_secret.secret["EXAMPLE_ROTATING_TOKEN"].version_destroy_ttl == "86400s"
    error_message = "version_destroy_ttl must be set to 86400s."
  }

  assert {
    condition     = length(google_secret_manager_secret_iam_member.accessor) == 1
    error_message = "IAM secretAccessor binding must be created for EXAMPLE_ROTATING_TOKEN."
  }
}

run "reject_invalid_secret_id_with_period" {
  command = plan

  variables {
    secrets = ["INVALID.SECRET.NAME"]
  }

  expect_failures = [
    var.secrets
  ]
}

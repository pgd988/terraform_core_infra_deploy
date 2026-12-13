mock_provider "google" {}

variables {
  project_id = "example-project-id"
  service_accounts_with_roles = {
    example-backend-sa = {
      display_name = "Example Backend SA"
      roles = [
        "roles/cloudsql.client",
        "roles/secretmanager.secretAccessor"
      ]
      workload_identity_users = [
        "serviceAccount:example-project-id.svc.id.goog[app-namespace/example-backend-ksa]"
      ]
    }
  }
}

run "verify_sa_roles_and_workload_identity_binding" {
  command = plan

  assert {
    condition     = google_service_account.service_accounts["example-backend-sa"].account_id == "example-backend-sa"
    error_message = "Service account example-backend-sa must be provisioned."
  }

  assert {
    condition     = length(google_project_iam_member.service_account_roles) == 2
    error_message = "Both project IAM roles must be bound additively."
  }

  assert {
    condition     = length(google_service_account_iam_member.workload_identity) == 1
    error_message = "Workload Identity binding must be created."
  }
}

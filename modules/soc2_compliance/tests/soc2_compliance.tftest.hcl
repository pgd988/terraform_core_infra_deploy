mock_provider "google" {}

variables {
  project_id                = "example-project-id"
  enable_project_audit_logs = true
}

run "verify_scoped_default_services_instead_of_all_services" {
  command = plan

  assert {
    condition     = length(google_project_iam_audit_config.project_audit_config) == 6
    error_message = "Default SOC2 audit logging should target the 6 high-value services instead of unbounded allServices."
  }

  assert {
    condition     = !contains(keys(google_project_iam_audit_config.project_audit_config), "allServices")
    error_message = "allServices must be opt-in, not the default."
  }

  assert {
    condition     = length(google_project_iam_audit_config.project_audit_config["storage.googleapis.com"].audit_log_config) == 3
    error_message = "ADMIN_READ, DATA_WRITE, and DATA_READ should be enabled by default."
  }
}

run "verify_data_read_toggle_and_exempted_members" {
  command = plan

  variables {
    enable_data_read_audit_logs = true
    data_read_exempted_members  = ["serviceAccount:gke-node-sa@example-project-id.iam.gserviceaccount.com"]
  }

  assert {
    condition = contains(
      one([for c in google_project_iam_audit_config.project_audit_config["storage.googleapis.com"].audit_log_config : c.exempted_members if c.log_type == "DATA_READ"]),
      "serviceAccount:gke-node-sa@example-project-id.iam.gserviceaccount.com"
    )
    error_message = "data_read_exempted_members must propagate to DATA_READ audit_log_config."
  }
}

run "verify_disable_data_read_for_finops" {
  command = plan

  variables {
    enable_data_read_audit_logs = false
  }

  assert {
    condition     = length(google_project_iam_audit_config.project_audit_config["storage.googleapis.com"].audit_log_config) == 2
    error_message = "Disabling DATA_READ must leave only ADMIN_READ and DATA_WRITE."
  }
}

run "reject_empty_audit_log_services" {
  command = plan

  variables {
    audit_log_services = []
  }

  expect_failures = [
    var.audit_log_services,
  ]
}

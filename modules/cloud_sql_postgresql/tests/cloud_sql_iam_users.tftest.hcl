mock_provider "google" {}

variables {
  project_id    = "example-project-id"
  region        = "europe-west1"
  instance_name = "example-postgres"
  network_id    = "projects/example-project-id/global/networks/core-vpc"
}

run "verify_private_ip_and_zero_default_real_groups" {
  command = plan

  assert {
    condition     = google_sql_database_instance.primary.settings[0].ip_configuration[0].ipv4_enabled == false
    error_message = "Cloud SQL must disable public IPv4 by default."
  }

  assert {
    condition     = length(google_sql_user.iam_group_users) == 0
    error_message = "No hardcoded IAM group users should exist by default."
  }
}

run "verify_passwordless_iam_users_and_replica" {
  command = plan

  variables {
    enable_ha                 = true
    enable_replica            = true
    iam_group_ro              = "db-ro@example.com"
    iam_service_account_users = ["app-sa@example-project-id.iam.gserviceaccount.com"]
  }

  assert {
    condition     = google_sql_database_instance.primary.settings[0].availability_type == "REGIONAL"
    error_message = "HA must set availability_type to REGIONAL."
  }

  assert {
    condition     = length(google_sql_database_instance.replica) == 1
    error_message = "Read replica should be created when enable_replica is true."
  }

  assert {
    condition     = google_sql_user.iam_sa_users["app-sa@example-project-id.iam.gserviceaccount.com"].name == "app-sa@example-project-id.iam"
    error_message = "IAM SA username must strip the .gserviceaccount.com suffix."
  }
}

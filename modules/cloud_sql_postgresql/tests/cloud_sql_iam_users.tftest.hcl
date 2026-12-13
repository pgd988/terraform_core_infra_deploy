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

  assert {
    condition     = google_sql_database_instance.primary.settings[0].insights_config[0].query_insights_enabled == false
    error_message = "Query Insights must default to disabled."
  }

  assert {
    condition     = google_sql_database_instance.primary.settings[0].insights_config[0].record_application_tags == false
    error_message = "record_application_tags must be false when Query Insights is disabled."
  }

  assert {
    condition     = google_sql_database_instance.primary.settings[0].insights_config[0].record_client_address == false
    error_message = "record_client_address must be false when Query Insights is disabled."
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

run "verify_query_insights_enabled_on_primary_and_replica" {
  command = plan

  variables {
    enable_replica                         = true
    enable_query_insights                  = true
    query_insights_plans_per_minute        = 10
    query_insights_string_length           = 2048
    query_insights_record_application_tags = true
    query_insights_record_client_address   = false
  }

  assert {
    condition     = google_sql_database_instance.primary.settings[0].insights_config[0].query_insights_enabled == true
    error_message = "Query Insights must enable on primary when enable_query_insights is true."
  }

  assert {
    condition     = google_sql_database_instance.primary.settings[0].insights_config[0].query_plans_per_minute == 10
    error_message = "Primary query_plans_per_minute must match configured value."
  }

  assert {
    condition     = google_sql_database_instance.primary.settings[0].insights_config[0].query_string_length == 2048
    error_message = "Primary query_string_length must match configured value."
  }

  assert {
    condition     = google_sql_database_instance.primary.settings[0].insights_config[0].record_application_tags == true
    error_message = "Primary record_application_tags must match configured value."
  }

  assert {
    condition     = google_sql_database_instance.primary.settings[0].insights_config[0].record_client_address == false
    error_message = "Primary record_client_address must match configured value."
  }

  assert {
    condition     = google_sql_database_instance.replica[0].settings[0].insights_config[0].query_insights_enabled == true
    error_message = "Query Insights must also enable on read replica when enable_query_insights is true."
  }

  assert {
    condition     = google_sql_database_instance.replica[0].settings[0].insights_config[0].query_string_length == 2048
    error_message = "Replica query_string_length must match configured value."
  }
}

run "reject_invalid_query_insights_plans_per_minute" {
  command = plan

  variables {
    enable_query_insights           = true
    query_insights_plans_per_minute = 25
  }

  expect_failures = [
    var.query_insights_plans_per_minute,
  ]
}

run "reject_invalid_query_insights_string_length" {
  command = plan

  variables {
    enable_query_insights        = true
    query_insights_string_length = 128
  }

  expect_failures = [
    var.query_insights_string_length,
  ]
}

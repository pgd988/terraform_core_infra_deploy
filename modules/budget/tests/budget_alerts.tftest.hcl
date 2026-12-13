mock_provider "google" {}

variables {
  project_id         = "example-project-id"
  billing_account_id = "000000-000000-000000"
}

run "verify_current_and_forecasted_thresholds_and_updates_rule" {
  command = plan

  variables {
    monitoring_notification_channels = [
      "projects/example-project-id/notificationChannels/1111111111"
    ]
    pubsub_topic = "projects/example-project-id/topics/billing-budget-alerts"
    service_budgets = {
      cloud_logging_cap = {
        display_name = "cloud-logging-monthly-budget"
        amount       = 50
        service_ids  = ["services/5490-F7B7-8DF6"]
      }
    }
  }

  assert {
    condition     = length([for r in google_billing_budget.general_budget.threshold_rules : r if r.spend_basis == "CURRENT_SPEND"]) == 4
    error_message = "General budget must configure 4 CURRENT_SPEND threshold rules by default."
  }

  assert {
    condition     = length([for r in google_billing_budget.general_budget.threshold_rules : r if r.spend_basis == "FORECASTED_SPEND"]) == 2
    error_message = "General budget must configure 2 FORECASTED_SPEND threshold rules by default."
  }

  assert {
    condition     = google_billing_budget.general_budget.all_updates_rule[0].enable_project_level_recipients == true
    error_message = "enable_project_level_recipients must default to true."
  }

  assert {
    condition     = length(google_billing_budget.general_budget.all_updates_rule[0].monitoring_notification_channels) == 1
    error_message = "Monitoring notification channels must be wired into all_updates_rule."
  }

  assert {
    condition     = google_billing_budget.general_budget.all_updates_rule[0].pubsub_topic == "projects/example-project-id/topics/billing-budget-alerts"
    error_message = "Pub/Sub topic must be wired into all_updates_rule."
  }

  assert {
    condition     = length([for r in google_billing_budget.service_budgets["cloud_logging_cap"].threshold_rules : r if r.spend_basis == "CURRENT_SPEND"]) == 4
    error_message = "Service budgets must inherit CURRENT_SPEND thresholds."
  }
}

run "reject_more_than_five_monitoring_channels" {
  command = plan

  variables {
    monitoring_notification_channels = [
      "projects/example-project-id/notificationChannels/1",
      "projects/example-project-id/notificationChannels/2",
      "projects/example-project-id/notificationChannels/3",
      "projects/example-project-id/notificationChannels/4",
      "projects/example-project-id/notificationChannels/5",
      "projects/example-project-id/notificationChannels/6"
    ]
  }

  expect_failures = [
    var.monitoring_notification_channels,
  ]
}

run "reject_zero_notification_recipients" {
  command = plan

  variables {
    disable_default_iam_recipients   = true
    enable_project_level_recipients  = false
    monitoring_notification_channels = []
    pubsub_topic                     = null
  }

  expect_failures = [
    google_billing_budget.general_budget,
  ]
}

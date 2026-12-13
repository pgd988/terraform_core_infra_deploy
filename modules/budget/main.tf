data "google_project" "project" {
  project_id = var.project_id
}

locals {
  has_notification_channels = length(var.monitoring_notification_channels) > 0
  has_pubsub_topic          = var.pubsub_topic != null && trimspace(var.pubsub_topic) != ""
  has_any_recipient = (
    !var.disable_default_iam_recipients ||
    var.enable_project_level_recipients ||
    local.has_notification_channels ||
    local.has_pubsub_topic
  )
}

resource "google_billing_budget" "general_budget" {
  billing_account = var.billing_account_id
  display_name    = var.general_budget_display_name

  budget_filter {
    projects = ["projects/${data.google_project.project.number}"]
  }

  amount {
    specified_amount {
      currency_code = var.currency_code
      units         = tostring(var.general_budget_amount)
    }
  }

  dynamic "threshold_rules" {
    for_each = var.current_spend_thresholds
    content {
      threshold_percent = threshold_rules.value
      spend_basis       = "CURRENT_SPEND"
    }
  }

  dynamic "threshold_rules" {
    for_each = var.forecasted_spend_thresholds
    content {
      threshold_percent = threshold_rules.value
      spend_basis       = "FORECASTED_SPEND"
    }
  }

  all_updates_rule {
    monitoring_notification_channels = local.has_notification_channels ? var.monitoring_notification_channels : null
    pubsub_topic                     = local.has_pubsub_topic ? var.pubsub_topic : null
    disable_default_iam_recipients   = var.disable_default_iam_recipients
    enable_project_level_recipients  = var.enable_project_level_recipients
  }

  lifecycle {
    precondition {
      condition     = local.has_any_recipient
      error_message = "At least one budget notification destination must be enabled (default IAM recipients, project-level recipients, monitoring_notification_channels, or pubsub_topic)."
    }
  }
}

resource "google_billing_budget" "service_budgets" {
  for_each        = var.service_budgets
  billing_account = var.billing_account_id
  display_name    = each.value.display_name

  budget_filter {
    projects = ["projects/${data.google_project.project.number}"]
    services = each.value.service_ids
  }

  amount {
    specified_amount {
      currency_code = var.currency_code
      units         = tostring(each.value.amount)
    }
  }

  dynamic "threshold_rules" {
    for_each = coalesce(each.value.current_spend_thresholds, var.current_spend_thresholds)
    content {
      threshold_percent = threshold_rules.value
      spend_basis       = "CURRENT_SPEND"
    }
  }

  dynamic "threshold_rules" {
    for_each = coalesce(each.value.forecasted_spend_thresholds, var.forecasted_spend_thresholds)
    content {
      threshold_percent = threshold_rules.value
      spend_basis       = "FORECASTED_SPEND"
    }
  }

  all_updates_rule {
    monitoring_notification_channels = local.has_notification_channels ? var.monitoring_notification_channels : null
    pubsub_topic                     = local.has_pubsub_topic ? var.pubsub_topic : null
    disable_default_iam_recipients   = var.disable_default_iam_recipients
    enable_project_level_recipients  = var.enable_project_level_recipients
  }

  lifecycle {
    precondition {
      condition     = local.has_any_recipient
      error_message = "At least one budget notification destination must be enabled (default IAM recipients, project-level recipients, monitoring_notification_channels, or pubsub_topic)."
    }
  }
}

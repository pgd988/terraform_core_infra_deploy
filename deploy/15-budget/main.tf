data "terraform_remote_state" "monitoring" {
  count   = var.use_monitoring_notification_channels && var.state_bucket != "" ? 1 : 0
  backend = "gcs"
  config = {
    bucket = var.state_bucket
    prefix = "terraform/state/deploy/monitoring"
  }
}

locals {
  remote_monitoring_channels = var.use_monitoring_notification_channels && var.state_bucket != "" ? try(
    data.terraform_remote_state.monitoring[0].outputs.notification_channel_ids,
    []
  ) : []

  combined_channels = distinct(compact(concat(
    local.remote_monitoring_channels != null ? local.remote_monitoring_channels : [],
    var.monitoring_notification_channels
  )))

  # GCP Billing Budgets allow at most 5 Cloud Monitoring notification channels per budget.
  capped_notification_channels = slice(local.combined_channels, 0, min(length(local.combined_channels), 5))

  logging_budget_enabled = coalesce(var.enable_logging_budget, var.enable_soc2_compliance)

  default_logging_budget = local.logging_budget_enabled ? {
    cloud_logging_cap = {
      display_name                = "cloud-logging-monthly-budget"
      amount                      = var.logging_budget_amount
      service_ids                 = ["services/5490-F7B7-8DF6"] # Cloud Logging API
      current_spend_thresholds    = var.current_spend_thresholds
      forecasted_spend_thresholds = var.forecasted_spend_thresholds
    }
  } : {}

  effective_service_budgets = merge(local.default_logging_budget, var.service_budgets)
}

module "budget" {
  source = "../../modules/budget"

  project_id                       = var.project_id
  billing_account_id               = var.billing_account_id
  currency_code                    = var.currency_code
  general_budget_amount            = var.general_budget_amount
  current_spend_thresholds         = var.current_spend_thresholds
  forecasted_spend_thresholds      = var.forecasted_spend_thresholds
  monitoring_notification_channels = local.capped_notification_channels
  pubsub_topic                     = var.pubsub_topic
  disable_default_iam_recipients   = var.disable_default_iam_recipients
  enable_project_level_recipients  = var.enable_project_level_recipients
  service_budgets                  = local.effective_service_budgets
}

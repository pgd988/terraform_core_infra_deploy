module "monitoring" {
  source = "../../modules/monitoring"

  project_id                 = var.project_id
  alert_emails               = var.alert_emails
  slack_channel_display_name = var.slack_channel_display_name
  slack_channel_id           = var.slack_channel_id
}

resource "google_monitoring_notification_channel" "email" {
  for_each     = toset(var.alert_emails)
  project      = var.project_id
  display_name = "Email Alert - ${each.value}"
  type         = "email"
  labels = {
    email_address = each.value
  }
}

data "google_monitoring_notification_channel" "slack" {
  count        = var.slack_channel_display_name != "" ? 1 : 0
  project      = var.project_id
  type         = "slack"
  display_name = var.slack_channel_display_name
}

locals {
  slack_channel_names = compact(concat(
    [for c in data.google_monitoring_notification_channel.slack : c.name],
    var.slack_channel_id != "" ? [var.slack_channel_id] : []
  ))

  notification_channels = compact(concat(
    [for c in google_monitoring_notification_channel.email : c.name],
    local.slack_channel_names
  ))
}

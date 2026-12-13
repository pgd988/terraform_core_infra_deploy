output "notification_channel_ids" {
  description = "Aggregated list of email and Slack notification channel resource names."
  value       = local.notification_channels
}

output "notification_channel_ids" {
  description = "Configured Cloud Monitoring notification channels."
  value       = module.monitoring.notification_channel_ids
}

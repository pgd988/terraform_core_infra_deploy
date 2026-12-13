variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "alert_emails" {
  description = "List of email addresses to register as Cloud Monitoring notification channels (e.g., alerts@example.com)."
  type        = list(string)
  default     = []
}

variable "slack_channel_display_name" {
  description = "Optional display name of an existing Slack notification channel configured in Cloud Console."
  type        = string
  default     = ""
}

variable "slack_channel_id" {
  description = "Optional full resource ID of an existing Slack notification channel."
  type        = string
  default     = ""
}

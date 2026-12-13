variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "Default GCP region."
  type        = string
  default     = "europe-west1"
}

variable "alert_emails" {
  description = "List of email addresses to receive monitoring alerts."
  type        = list(string)
  default     = []
}

variable "slack_channel_display_name" {
  description = "Optional display name of an existing Slack notification channel."
  type        = string
  default     = ""
}

variable "slack_channel_id" {
  description = "Optional direct resource ID of an existing Slack notification channel."
  type        = string
  default     = ""
}

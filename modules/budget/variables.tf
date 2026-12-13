variable "billing_account_id" {
  description = "GCP Billing Account ID (format: XXXXXX-XXXXXX-XXXXXX)."
  type        = string
  sensitive   = true
}

variable "project_id" {
  description = "The GCP project ID to scope budgets to."
  type        = string
}

variable "currency_code" {
  description = "ISO-4217 currency code for budget amounts."
  type        = string
  default     = "USD"
}

variable "general_budget_display_name" {
  description = "Display name for the general project budget."
  type        = string
  default     = "general-project-budget"
}

variable "general_budget_amount" {
  description = "Monthly general project spend guardrail."
  type        = number
  default     = 500
}

variable "current_spend_thresholds" {
  description = "Actual (CURRENT_SPEND) alert thresholds catching immediate intra-month spikes (e.g., logging/egress surges)."
  type        = list(number)
  default     = [0.5, 0.8, 0.9, 1.0]
}

variable "forecasted_spend_thresholds" {
  description = "Forecasted (FORECASTED_SPEND) alert thresholds for early trend warnings."
  type        = list(number)
  default     = [0.8, 1.0]
}

variable "monitoring_notification_channels" {
  description = "Up to 5 Cloud Monitoring notification channel resource names (email, Slack, PagerDuty) to receive budget alerts."
  type        = list(string)
  default     = []

  validation {
    condition     = length(var.monitoring_notification_channels) <= 5
    error_message = "GCP Billing Budgets support a maximum of 5 monitoring_notification_channels."
  }
}

variable "pubsub_topic" {
  description = "Optional Cloud Pub/Sub topic resource name (projects/<project>/topics/<topic>) for programmatic budget notifications."
  type        = string
  default     = null
}

variable "disable_default_iam_recipients" {
  description = "Disable default budget emails to Billing Account Administrators/Users (requires at least one other notification channel, Pub/Sub topic, or project-level recipient)."
  type        = bool
  default     = false
}

variable "enable_project_level_recipients" {
  description = "Send budget alerts to project-level Owners/Editors in addition to Billing Account roles."
  type        = bool
  default     = true
}

variable "service_budgets" {
  description = "Optional map of service-scoped budgets (e.g., Cloud Logging or Vertex AI caps)."
  type = map(object({
    display_name                = string
    amount                      = number
    service_ids                 = list(string)
    current_spend_thresholds    = optional(list(number), null)
    forecasted_spend_thresholds = optional(list(number), null)
  }))
  default = {}
}

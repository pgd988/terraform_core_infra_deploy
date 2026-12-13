variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "Default GCP region."
  type        = string
  default     = "europe-west1"
}

variable "state_bucket" {
  description = "GCS bucket storing Terraform remote states (used to auto-wire notification channels from 14-monitoring)."
  type        = string
  default     = ""
}

variable "billing_account_id" {
  description = "GCP Billing Account ID (format: XXXXXX-XXXXXX-XXXXXX)."
  type        = string
  sensitive   = true
}

variable "currency_code" {
  type    = string
  default = "USD"
}

variable "general_budget_amount" {
  type    = number
  default = 500
}

variable "current_spend_thresholds" {
  description = "Actual (CURRENT_SPEND) alert thresholds catching immediate intra-month spend spikes."
  type        = list(number)
  default     = [0.5, 0.8, 0.9, 1.0]
}

variable "forecasted_spend_thresholds" {
  description = "Forecasted (FORECASTED_SPEND) alert thresholds."
  type        = list(number)
  default     = [0.8, 1.0]
}

variable "use_monitoring_notification_channels" {
  description = "Automatically attach Cloud Monitoring notification channels exported by 14-monitoring (capped at GCP's 5-channel limit)."
  type        = bool
  default     = true
}

variable "monitoring_notification_channels" {
  description = "Optional explicit Cloud Monitoring notification channel resource names (merged with 14-monitoring outputs)."
  type        = list(string)
  default     = []
}

variable "pubsub_topic" {
  description = "Optional Cloud Pub/Sub topic resource name for programmatic FinOps alerts/webhooks."
  type        = string
  default     = null
}

variable "disable_default_iam_recipients" {
  description = "Disable default emails to Billing Account Administrators/Users."
  type        = bool
  default     = false
}

variable "enable_project_level_recipients" {
  description = "Send budget alerts to project Owners/Editors."
  type        = bool
  default     = true
}

variable "enable_soc2_compliance" {
  description = "Top-level SOC2 switch (auto-enables the Cloud Logging budget guardrail when enable_logging_budget is null)."
  type        = bool
  default     = false
}

variable "enable_logging_budget" {
  description = "Optional explicit toggle for the dedicated Cloud Logging service budget (defaults to enable_soc2_compliance when null)."
  type        = bool
  default     = null
}

variable "logging_budget_amount" {
  description = "Monthly Cloud Logging (services/5490-F7B7-8DF6) spend cap to catch Flow Log or Data Access audit log surges."
  type        = number
  default     = 50
}

variable "service_budgets" {
  description = "Optional map of custom service-scoped budgets."
  type = map(object({
    display_name                = string
    amount                      = number
    service_ids                 = list(string)
    current_spend_thresholds    = optional(list(number), null)
    forecasted_spend_thresholds = optional(list(number), null)
  }))
  default = {}
}

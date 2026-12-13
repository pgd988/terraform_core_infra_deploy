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

variable "threshold_percents" {
  description = "Forecasted spend alert thresholds (e.g., [0.5, 0.8, 0.9, 1.0])."
  type        = list(number)
  default     = [0.8, 0.9, 1.0]
}

variable "service_budgets" {
  description = "Optional map of service-scoped budgets (e.g., AI/ML or BigQuery caps)."
  type = map(object({
    display_name       = string
    amount             = number
    service_ids        = list(string)
    threshold_percents = optional(list(number), null)
  }))
  default = {}
}

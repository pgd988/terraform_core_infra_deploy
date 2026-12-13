variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "Default GCP region."
  type        = string
  default     = "europe-west1"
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

variable "service_budgets" {
  description = "Optional map of service-scoped budgets."
  type = map(object({
    display_name       = string
    amount             = number
    service_ids        = list(string)
    threshold_percents = optional(list(number), null)
  }))
  default = {}
}

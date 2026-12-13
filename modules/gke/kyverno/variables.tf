variable "enable_kyverno" {
  description = "Deploy the Kyverno admission policy engine and baseline policies."
  type        = bool
  default     = false
}

variable "kyverno_chart_version" {
  description = "Pinned Helm chart version for kyverno."
  type        = string
  default     = "3.9.2"
}

variable "kyverno_mode" {
  description = "Kyverno v1 policy validationFailureAction: Audit or Enforce."
  type        = string
  default     = "Audit"

  validation {
    condition     = contains(["Audit", "Enforce", "audit", "enforce"], var.kyverno_mode)
    error_message = "kyverno_mode must be Audit or Enforce."
  }
}

variable "node_selector_env" {
  description = "Node selector env label for Kyverno pods."
  type        = string
  default     = "default"
}

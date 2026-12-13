variable "enable_kyverno" {
  description = "Deploy the Kyverno admission policy engine and baseline policies."
  type        = bool
  default     = false
}

variable "kyverno_mode" {
  description = "Kyverno policy validation mode: audit or enforce."
  type        = string
  default     = "audit"

  validation {
    condition     = contains(["audit", "enforce", "Audit", "Enforce"], var.kyverno_mode)
    error_message = "kyverno_mode must be audit or enforce."
  }
}

variable "node_selector_env" {
  description = "Node selector env label for Kyverno pods."
  type        = string
  default     = "default"
}

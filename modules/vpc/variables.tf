variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "network_name" {
  description = "The name of the VPC network."
  type        = string
}

variable "region" {
  description = "Primary GCP region (used for Cloud Router and Cloud NAT when enabled)."
  type        = string
  default     = "europe-west1"
}

variable "routing_mode" {
  description = "The network dynamic routing mode (REGIONAL or GLOBAL)."
  type        = string
  default     = "GLOBAL"
}

variable "subnets" {
  description = "List of subnetworks to create in this VPC."
  type = list(object({
    subnet_name           = string
    subnet_ip             = string
    subnet_region         = string
    subnet_private_access = optional(bool, true)
    enable_flow_logs      = optional(bool, false)
    secondary_ip_ranges = optional(list(object({
      range_name    = string
      ip_cidr_range = string
    })), [])
  }))
}

variable "enable_flow_logs" {
  description = "Force-enable VPC Flow Logs on all subnets (e.g., for SOC2 compliance)."
  type        = bool
  default     = false
}

variable "flow_logs_aggregation_interval" {
  description = "VPC Flow Logs aggregation window (INTERVAL_5_MIN default balances observability and FinOps vs INTERVAL_5_SEC)."
  type        = string
  default     = "INTERVAL_5_MIN"

  validation {
    condition     = contains(["INTERVAL_5_SEC", "INTERVAL_30_SEC", "INTERVAL_1_MIN", "INTERVAL_5_MIN", "INTERVAL_10_MIN", "INTERVAL_15_MIN"], var.flow_logs_aggregation_interval)
    error_message = "flow_logs_aggregation_interval must be one of INTERVAL_5_SEC, INTERVAL_30_SEC, INTERVAL_1_MIN, INTERVAL_5_MIN, INTERVAL_10_MIN, or INTERVAL_15_MIN."
  }
}

variable "flow_logs_sampling" {
  description = "Fraction of VPC flows sampled (0.0 to 1.0; defaults to 0.1 = 10% for FinOps efficiency)."
  type        = number
  default     = 0.1

  validation {
    condition     = var.flow_logs_sampling >= 0 && var.flow_logs_sampling <= 1
    error_message = "flow_logs_sampling must be between 0.0 and 1.0."
  }
}

variable "flow_logs_metadata" {
  description = "VPC Flow Logs metadata mode: INCLUDE_ALL_METADATA, EXCLUDE_ALL_METADATA, or CUSTOM_METADATA."
  type        = string
  default     = "INCLUDE_ALL_METADATA"

  validation {
    condition     = contains(["INCLUDE_ALL_METADATA", "EXCLUDE_ALL_METADATA", "CUSTOM_METADATA"], var.flow_logs_metadata)
    error_message = "flow_logs_metadata must be INCLUDE_ALL_METADATA, EXCLUDE_ALL_METADATA, or CUSTOM_METADATA."
  }
}

variable "flow_logs_filter_expr" {
  description = "Optional CEL filter expression to drop noisy flows before Cloud Logging ingestion (e.g., \"!inIpRange(dest_ip, '169.254.169.254/32')\")."
  type        = string
  default     = null
}

variable "enable_cloud_nat" {
  description = "Provision Cloud Router and Cloud NAT with a static external IP for private workloads."
  type        = bool
  default     = false
}

variable "enable_private_services_access" {
  description = "Allocate internal VPC peering range and Service Networking connection for Cloud SQL / managed services."
  type        = bool
  default     = true
}

variable "private_services_prefix_length" {
  description = "CIDR prefix length reserved for Private Services Access (e.g., 16 for /16)."
  type        = number
  default     = 16
}

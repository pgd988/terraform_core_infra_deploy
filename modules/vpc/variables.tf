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

variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "Primary GCP region."
  type        = string
  default     = "europe-west1"
}

variable "network_name" {
  description = "Primary VPC network name."
  type        = string
  default     = "core-vpc"
}

variable "enable_soc2_compliance" {
  description = "Enable SOC2 networking defaults (flow logs + Cloud NAT)."
  type        = bool
  default     = false
}

variable "enable_cloud_nat" {
  description = "Enable Cloud NAT for outbound internet access from private workloads."
  type        = bool
  default     = true
}

variable "enable_private_services_access" {
  description = "Enable Private Services Access VPC peering for Cloud SQL."
  type        = bool
  default     = true
}

variable "subnets" {
  description = "Subnetworks for the primary VPC."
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
  default = [
    {
      subnet_name           = "core-subnet-europe-west1"
      subnet_ip             = "10.0.0.0/24"
      subnet_region         = "europe-west1"
      subnet_private_access = true
      secondary_ip_ranges = [
        {
          range_name    = "gke-pods"
          ip_cidr_range = "10.10.0.0/16"
        },
        {
          range_name    = "gke-services"
          ip_cidr_range = "10.20.0.0/20"
        }
      ]
    }
  ]
}

variable "enable_sandbox_vpc" {
  description = "Optionally create an isolated secondary sandbox VPC."
  type        = bool
  default     = false
}

variable "sandbox_network_name" {
  description = "Name of the optional isolated sandbox VPC."
  type        = string
  default     = "sandbox-vpc"
}

variable "sandbox_subnets" {
  description = "Subnetworks for the optional sandbox VPC."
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
  default = [
    {
      subnet_name           = "sandbox-subnet-europe-west1"
      subnet_ip             = "10.50.0.0/24"
      subnet_region         = "europe-west1"
      subnet_private_access = true
    }
  ]
}

variable "custom_firewall_rules" {
  description = "Optional custom firewall rules for the primary VPC."
  type = list(object({
    name                    = string
    description             = optional(string)
    direction               = optional(string, "INGRESS")
    priority                = optional(number, 1000)
    ranges                  = optional(list(string), [])
    source_tags             = optional(list(string))
    source_service_accounts = optional(list(string))
    target_tags             = optional(list(string))
    target_service_accounts = optional(list(string))
    allow = optional(list(object({
      protocol = string
      ports    = optional(list(string))
    })), [])
    deny = optional(list(object({
      protocol = string
      ports    = optional(list(string))
    })), [])
    log_config = optional(object({
      metadata = string
    }))
  }))
  default = []
}

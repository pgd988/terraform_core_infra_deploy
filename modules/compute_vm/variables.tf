variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "create_vm" {
  description = "Whether to create the VM and associated resources."
  type        = bool
  default     = true
}

variable "name" {
  description = "Name of the Compute Engine VM."
  type        = string
}

variable "machine_type" {
  description = "GCE machine type."
  type        = string
}

variable "zone" {
  description = "GCP zone."
  type        = string
}

variable "region" {
  description = "GCP region (used for static IP allocation)."
  type        = string
}

variable "deletion_protection" {
  description = "Protect the VM against accidental deletion."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Network firewall tags for the VM."
  type        = list(string)
  default     = ["ssh-allow"]
}

variable "boot_disk_image" {
  description = "OS image for the boot disk."
  type        = string
}

variable "boot_disk_size" {
  description = "Boot disk size in GB."
  type        = number
}

variable "boot_disk_type" {
  description = "Boot disk type (pd-standard, pd-balanced, pd-ssd)."
  type        = string
  default     = "pd-balanced"
}

variable "boot_disk_auto_delete" {
  description = "Auto-delete boot disk on VM deletion (defaults to false to protect data)."
  type        = bool
  default     = false
}

variable "resource_policies" {
  description = "List of snapshot schedule resource policy names to attach to the boot disk."
  type        = list(string)
  default     = []
}

variable "subnetwork_id" {
  description = "Subnetwork self-link/ID."
  type        = string
}

variable "ip_type" {
  description = "IP allocation mode: EXTERNAL_STATIC, EXTERNAL_EPHEMERAL, INTERNAL_STATIC, or INTERNAL_EPHEMERAL."
  type        = string
  default     = "INTERNAL_EPHEMERAL"

  validation {
    condition     = contains(["EXTERNAL_STATIC", "EXTERNAL_EPHEMERAL", "INTERNAL_STATIC", "INTERNAL_EPHEMERAL"], var.ip_type)
    error_message = "ip_type must be EXTERNAL_STATIC, EXTERNAL_EPHEMERAL, INTERNAL_STATIC, or INTERNAL_EPHEMERAL."
  }
}

variable "metadata" {
  description = "Optional GCE instance metadata map."
  type        = map(string)
  default     = {}
}

variable "labels" {
  description = "GCP resource labels."
  type        = map(string)
  default     = {}
}

variable "kms_key_name" {
  description = "Optional Cloud KMS CryptoKey ID for boot disk CMEK."
  type        = string
  default     = ""
}

variable "enable_confidential_compute" {
  description = "Enable Confidential Computing on the VM."
  type        = bool
  default     = false
}

variable "enable_oslogin" {
  description = "Enable OS Login IAM-based SSH authentication."
  type        = bool
  default     = true
}

variable "create_instance_group" {
  description = "Create an unmanaged instance group containing this VM."
  type        = bool
  default     = false
}

variable "instance_group_named_ports" {
  description = "Named ports exposed by the unmanaged instance group."
  type = list(object({
    name = string
    port = number
  }))
  default = []
}

variable "service_account_email" {
  description = "Dedicated least-privilege Service Account email attached to the VM (required; Default Compute Engine SA is prohibited)."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.service_account_email) != "" && !endswith(lower(trimspace(var.service_account_email)), "-compute@developer.gserviceaccount.com")
    error_message = "service_account_email must be a non-empty dedicated Service Account email and must not use the Default Compute Engine Service Account (*-compute@developer.gserviceaccount.com)."
  }
}

variable "service_account_scopes" {
  description = "Least-privilege OAuth scopes for the attached VM Service Account."
  type        = list(string)
  default = [
    "https://www.googleapis.com/auth/logging.write",
    "https://www.googleapis.com/auth/monitoring.write",
    "https://www.googleapis.com/auth/devstorage.read_only"
  ]
}

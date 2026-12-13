variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "region" {
  description = "GCP region."
  type        = string
  default     = "europe-west1"
}

variable "zone" {
  description = "GCP zone."
  type        = string
  default     = "europe-west1-b"
}

variable "state_bucket" {
  description = "GCS bucket storing Terraform remote states."
  type        = string
}

variable "enable_soc2_compliance" {
  description = "Enforce SOC2 VM rules (Confidential Compute n2d-standard-2, CMEK, no external-IP VMs)."
  type        = bool
  default     = false
}

variable "enable_app_vm" {
  type    = bool
  default = false
}

variable "enable_db_vm" {
  type    = bool
  default = false
}

variable "enable_rmq_vm" {
  type    = bool
  default = false
}

variable "enable_redis_vm" {
  type    = bool
  default = false
}

variable "enable_monitoring_vm" {
  type    = bool
  default = false
}

variable "rmq_admin_port" {
  type    = number
  default = 15672
}

variable "ubuntu_image" {
  type    = string
  default = "ubuntu-os-cloud/ubuntu-2204-lts"
}

variable "boot_disk_auto_delete" {
  description = "Auto-delete VM boot disks on destroy (defaults to false)."
  type        = bool
  default     = false
}

variable "enable_default_snapshot_schedule" {
  description = "Create and attach a daily disk snapshot schedule policy to VMs."
  type        = bool
  default     = true
}

variable "snapshot_schedule_start_time" {
  description = "UTC start time (HH:MM) for daily disk snapshots."
  type        = string
  default     = "03:00"
}

variable "snapshot_retention_days" {
  description = "Maximum days to retain automated disk snapshots."
  type        = number
  default     = 14
}

variable "vm_types" {
  type = map(string)
  default = {
    app        = "e2-standard-2"
    db         = "e2-standard-2"
    rmq        = "e2-medium"
    redis      = "e2-medium"
    monitoring = "e2-standard-2"
  }
}

variable "vm_boot_disk_sizes" {
  type = map(number)
  default = {
    app        = 30
    db         = 50
    rmq        = 30
    redis      = 20
    monitoring = 50
  }
}

variable "vm_service_account_name" {
  description = "Default least-privilege Service Account ID created in 05-iam for Compute Engine VMs."
  type        = string
  default     = "vm-workload-sa"
}

variable "vm_service_account_emails" {
  description = "Optional per-role dedicated Service Account email overrides (keys: app, db, rmq, redis, monitoring)."
  type        = map(string)
  default     = {}

  validation {
    condition = alltrue([
      for email in values(var.vm_service_account_emails) :
      trimspace(email) != "" && !endswith(lower(trimspace(email)), "-compute@developer.gserviceaccount.com")
    ])
    error_message = "vm_service_account_emails must not contain empty values or the Default Compute Engine Service Account."
  }
}

variable "vm_service_account_scopes" {
  description = "Least-privilege OAuth scopes for VM Service Accounts."
  type        = list(string)
  default = [
    "https://www.googleapis.com/auth/logging.write",
    "https://www.googleapis.com/auth/monitoring.write",
    "https://www.googleapis.com/auth/devstorage.read_only"
  ]
}

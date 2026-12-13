locals {
  common_labels = {
    managed-by = "terraform"
    config     = "platform-deploy-vms"
    project    = var.project_id
  }

  default_resource_policies = var.enable_default_snapshot_schedule ? [google_compute_resource_policy.default_daily[0].name] : []

  subnet_name   = "core-subnet-${var.region}"
  subnetwork_id = try(data.terraform_remote_state.network.outputs.subnets["${var.region}/${local.subnet_name}"].id, "projects/${var.project_id}/regions/${var.region}/subnetworks/${local.subnet_name}")
  kms_key_name  = var.enable_soc2_compliance ? try(data.terraform_remote_state.security[0].outputs.kms_key_id, "") : ""

  default_vm_service_account = try(
    data.terraform_remote_state.iam.outputs.service_accounts[var.vm_service_account_name],
    "${var.vm_service_account_name}@${var.project_id}.iam.gserviceaccount.com"
  )
}

data "terraform_remote_state" "network" {
  backend = "gcs"
  config = {
    bucket = var.state_bucket
    prefix = "terraform/state/deploy/network"
  }
}

data "terraform_remote_state" "security" {
  count   = var.enable_soc2_compliance ? 1 : 0
  backend = "gcs"
  config = {
    bucket = var.state_bucket
    prefix = "terraform/state/deploy/security"
  }
}

data "terraform_remote_state" "iam" {
  backend = "gcs"
  config = {
    bucket = var.state_bucket
    prefix = "terraform/state/deploy/iam"
  }
}

module "app_vm" {
  source = "../../modules/compute_vm"

  project_id                  = var.project_id
  create_vm                   = var.enable_app_vm && !var.enable_soc2_compliance
  name                        = "app-vm"
  machine_type                = var.enable_soc2_compliance ? "n2d-standard-2" : var.vm_types["app"]
  zone                        = var.zone
  region                      = var.region
  subnetwork_id               = local.subnetwork_id
  boot_disk_image             = var.ubuntu_image
  boot_disk_size              = var.vm_boot_disk_sizes["app"]
  boot_disk_auto_delete       = var.boot_disk_auto_delete
  ip_type                     = "EXTERNAL_STATIC"
  tags                        = ["ssh-allow", "app"]
  labels                      = merge(local.common_labels, { role = "app" })
  kms_key_name                = local.kms_key_name
  enable_confidential_compute = var.enable_soc2_compliance
  enable_oslogin              = true
  service_account_email       = lookup(var.vm_service_account_emails, "app", local.default_vm_service_account)
  service_account_scopes      = var.vm_service_account_scopes
  resource_policies           = local.default_resource_policies
}

module "db_vm" {
  source = "../../modules/compute_vm"

  project_id                  = var.project_id
  create_vm                   = var.enable_db_vm
  name                        = "db-vm"
  machine_type                = var.enable_soc2_compliance ? "n2d-standard-2" : var.vm_types["db"]
  zone                        = var.zone
  region                      = var.region
  subnetwork_id               = local.subnetwork_id
  boot_disk_image             = var.ubuntu_image
  boot_disk_size              = var.vm_boot_disk_sizes["db"]
  boot_disk_auto_delete       = var.boot_disk_auto_delete
  ip_type                     = "INTERNAL_STATIC"
  tags                        = ["ssh-allow", "db"]
  labels                      = merge(local.common_labels, { role = "db" })
  kms_key_name                = local.kms_key_name
  enable_confidential_compute = var.enable_soc2_compliance
  enable_oslogin              = true
  service_account_email       = lookup(var.vm_service_account_emails, "db", local.default_vm_service_account)
  service_account_scopes      = var.vm_service_account_scopes
  resource_policies           = local.default_resource_policies
}

module "rmq_vm" {
  source = "../../modules/compute_vm"

  project_id                  = var.project_id
  create_vm                   = var.enable_rmq_vm
  name                        = "rmq-vm"
  machine_type                = var.enable_soc2_compliance ? "n2d-standard-2" : var.vm_types["rmq"]
  zone                        = var.zone
  region                      = var.region
  subnetwork_id               = local.subnetwork_id
  boot_disk_image             = var.ubuntu_image
  boot_disk_size              = var.vm_boot_disk_sizes["rmq"]
  boot_disk_auto_delete       = var.boot_disk_auto_delete
  ip_type                     = "INTERNAL_STATIC"
  tags                        = ["ssh-allow"]
  labels                      = merge(local.common_labels, { role = "rmq" })
  kms_key_name                = local.kms_key_name
  enable_confidential_compute = var.enable_soc2_compliance
  enable_oslogin              = true
  service_account_email       = lookup(var.vm_service_account_emails, "rmq", local.default_vm_service_account)
  service_account_scopes      = var.vm_service_account_scopes
  create_instance_group       = true
  instance_group_named_ports  = [{ name = "http", port = var.rmq_admin_port }]
  resource_policies           = local.default_resource_policies
}

module "redis_vm" {
  source = "../../modules/compute_vm"

  project_id                  = var.project_id
  create_vm                   = var.enable_redis_vm
  name                        = "redis-vm"
  machine_type                = var.enable_soc2_compliance ? "n2d-standard-2" : var.vm_types["redis"]
  zone                        = var.zone
  region                      = var.region
  subnetwork_id               = local.subnetwork_id
  boot_disk_image             = var.ubuntu_image
  boot_disk_size              = var.vm_boot_disk_sizes["redis"]
  boot_disk_auto_delete       = var.boot_disk_auto_delete
  ip_type                     = "INTERNAL_EPHEMERAL"
  tags                        = ["ssh-allow"]
  labels                      = merge(local.common_labels, { role = "redis" })
  kms_key_name                = local.kms_key_name
  enable_confidential_compute = var.enable_soc2_compliance
  enable_oslogin              = true
  service_account_email       = lookup(var.vm_service_account_emails, "redis", local.default_vm_service_account)
  service_account_scopes      = var.vm_service_account_scopes
  resource_policies           = local.default_resource_policies
}

module "monitoring_vm" {
  source = "../../modules/compute_vm"

  project_id                  = var.project_id
  create_vm                   = var.enable_monitoring_vm && !var.enable_soc2_compliance
  name                        = "monitoring-vm"
  machine_type                = var.enable_soc2_compliance ? "n2d-standard-2" : var.vm_types["monitoring"]
  zone                        = var.zone
  region                      = var.region
  subnetwork_id               = local.subnetwork_id
  boot_disk_image             = var.ubuntu_image
  boot_disk_size              = var.vm_boot_disk_sizes["monitoring"]
  boot_disk_auto_delete       = var.boot_disk_auto_delete
  ip_type                     = "EXTERNAL_STATIC"
  tags                        = ["ssh-allow"]
  labels                      = merge(local.common_labels, { role = "monitoring" })
  kms_key_name                = local.kms_key_name
  enable_confidential_compute = var.enable_soc2_compliance
  enable_oslogin              = true
  service_account_email       = lookup(var.vm_service_account_emails, "monitoring", local.default_vm_service_account)
  service_account_scopes      = var.vm_service_account_scopes
  resource_policies           = local.default_resource_policies
}

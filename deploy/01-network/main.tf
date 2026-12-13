module "vpc" {
  source = "../../modules/vpc"

  project_id                     = var.project_id
  network_name                   = var.network_name
  region                         = var.region
  subnets                        = var.subnets
  enable_flow_logs               = var.enable_soc2_compliance
  enable_cloud_nat               = var.enable_soc2_compliance || var.enable_cloud_nat
  enable_private_services_access = var.enable_private_services_access
}

module "firewall" {
  source = "../../modules/firewall"

  project_id   = var.project_id
  network_name = module.vpc.network_name
  custom_rules = var.custom_firewall_rules
}

module "sandbox_vpc" {
  source = "../../modules/vpc"
  count  = var.enable_sandbox_vpc ? 1 : 0

  project_id                     = var.project_id
  network_name                   = var.sandbox_network_name
  region                         = var.region
  subnets                        = var.sandbox_subnets
  enable_flow_logs               = var.enable_soc2_compliance
  enable_cloud_nat               = false
  enable_private_services_access = false
}

module "sandbox_firewall" {
  source = "../../modules/firewall"
  count  = var.enable_sandbox_vpc ? 1 : 0

  project_id   = var.project_id
  network_name = module.sandbox_vpc[0].network_name
}

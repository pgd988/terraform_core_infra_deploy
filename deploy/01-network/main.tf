locals {
  default_subnets = [
    {
      subnet_name           = "core-subnet-${var.region}"
      subnet_ip             = var.primary_subnet_cidr
      subnet_region         = var.region
      subnet_private_access = true
      enable_flow_logs      = false
      secondary_ip_ranges = [
        {
          range_name    = "gke-pods"
          ip_cidr_range = var.gke_pods_cidr
        },
        {
          range_name    = "gke-services"
          ip_cidr_range = var.gke_services_cidr
        }
      ]
    }
  ]

  default_sandbox_subnets = [
    {
      subnet_name           = "sandbox-subnet-${var.region}"
      subnet_ip             = var.sandbox_subnet_cidr
      subnet_region         = var.region
      subnet_private_access = true
      enable_flow_logs      = false
      secondary_ip_ranges   = []
    }
  ]

  effective_subnets         = length(var.subnets) > 0 ? var.subnets : local.default_subnets
  effective_sandbox_subnets = length(var.sandbox_subnets) > 0 ? var.sandbox_subnets : local.default_sandbox_subnets
}

module "vpc" {
  source = "../../modules/vpc"

  project_id                     = var.project_id
  network_name                   = var.network_name
  region                         = var.region
  subnets                        = local.effective_subnets
  enable_flow_logs               = coalesce(var.enable_flow_logs, var.enable_soc2_compliance)
  flow_logs_aggregation_interval = var.flow_logs_aggregation_interval
  flow_logs_sampling             = var.flow_logs_sampling
  flow_logs_metadata             = var.flow_logs_metadata
  flow_logs_filter_expr          = var.flow_logs_filter_expr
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
  subnets                        = local.effective_sandbox_subnets
  enable_flow_logs               = var.enable_sandbox_flow_logs
  flow_logs_aggregation_interval = var.flow_logs_aggregation_interval
  flow_logs_sampling             = var.flow_logs_sampling
  flow_logs_metadata             = var.flow_logs_metadata
  flow_logs_filter_expr          = var.flow_logs_filter_expr
  enable_cloud_nat               = false
  enable_private_services_access = false
}

module "sandbox_firewall" {
  source = "../../modules/firewall"
  count  = var.enable_sandbox_vpc ? 1 : 0

  project_id   = var.project_id
  network_name = module.sandbox_vpc[0].network_name
}

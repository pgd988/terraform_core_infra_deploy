locals {
  common_labels = {
    managed-by = "terraform"
    config     = "platform-deploy-security"
    project    = var.project_id
  }
}

data "google_project" "current" {
  project_id = var.project_id
}

module "soc2_compliance" {
  source = "../../modules/soc2_compliance"

  project_id                = var.project_id
  enable_project_audit_logs = var.enable_soc2_compliance
}

module "kms" {
  source = "../../modules/kms"

  project_id  = var.project_id
  region      = var.region
  enable_cmek = var.enable_soc2_compliance
}

module "vpc_service_controls" {
  source = "../../modules/vpc_service_controls"
  count  = var.enable_vpc_service_controls ? 1 : 0

  policy_id             = var.access_context_manager_policy_id
  project_id            = var.project_id
  project_number        = data.google_project.current.number
  restricted_services   = var.vpc_sc_restricted_services
  developer_ip_ranges   = var.vpc_sc_developer_ip_ranges
  developer_iam_members = var.vpc_sc_developer_iam_members
}

module "secret_manager" {
  source = "../../modules/secret_manager"

  project_id  = var.project_id
  secrets     = var.secrets
  secrets_map = var.secrets_map
  labels      = local.common_labels
}

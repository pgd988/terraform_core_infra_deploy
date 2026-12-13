module "iam" {
  source = "../../modules/iam"

  project_id                  = var.project_id
  service_accounts            = var.service_accounts
  service_account_roles       = var.service_account_roles
  service_accounts_with_roles = var.service_accounts_with_roles
}

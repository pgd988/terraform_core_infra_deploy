module "budget" {
  source = "../../modules/budget"

  project_id            = var.project_id
  billing_account_id    = var.billing_account_id
  currency_code         = var.currency_code
  general_budget_amount = var.general_budget_amount
  service_budgets       = var.service_budgets
}

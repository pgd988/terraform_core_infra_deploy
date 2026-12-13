data "google_project" "project" {
  project_id = var.project_id
}

resource "google_billing_budget" "general_budget" {
  billing_account = var.billing_account_id
  display_name    = var.general_budget_display_name

  budget_filter {
    projects = ["projects/${data.google_project.project.number}"]
  }

  amount {
    specified_amount {
      currency_code = var.currency_code
      units         = tostring(var.general_budget_amount)
    }
  }

  dynamic "threshold_rules" {
    for_each = var.threshold_percents
    content {
      threshold_percent = threshold_rules.value
      spend_basis       = "FORECASTED_SPEND"
    }
  }
}

resource "google_billing_budget" "service_budgets" {
  for_each        = var.service_budgets
  billing_account = var.billing_account_id
  display_name    = each.value.display_name

  budget_filter {
    projects = ["projects/${data.google_project.project.number}"]
    services = each.value.service_ids
  }

  amount {
    specified_amount {
      currency_code = var.currency_code
      units         = tostring(each.value.amount)
    }
  }

  dynamic "threshold_rules" {
    for_each = coalesce(each.value.threshold_percents, var.threshold_percents)
    content {
      threshold_percent = threshold_rules.value
      spend_basis       = "FORECASTED_SPEND"
    }
  }
}

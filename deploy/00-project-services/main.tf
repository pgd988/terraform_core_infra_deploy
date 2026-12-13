module "project_services" {
  source = "../../modules/project_services"

  project_id   = var.project_id
  enabled_apis = var.enabled_apis != null ? var.enabled_apis : null
}

data "terraform_remote_state" "vms" {
  count   = var.enable_rmq_vm ? 1 : 0
  backend = "gcs"
  config = {
    bucket = var.state_bucket
    prefix = "terraform/state/deploy/vms"
  }
}

module "load_balancer" {
  source = "../../modules/load_balancer"

  project_id                 = var.project_id
  create_lb                  = var.enable_lb
  lb_name                    = var.lb_name
  main_domain                = var.main_domain
  additional_ssl_domains     = var.additional_ssl_domains
  ssl_policy_profile         = var.ssl_policy_profile
  ssl_policy_min_tls_version = var.ssl_policy_min_tls_version
  zone                       = var.zone
  neg_zones                  = var.neg_zones
  enable_helm                = var.enable_helm
  enable_argocd              = var.enable_argocd
  argocd_domain              = var.argocd_domain
  enable_rmq_vm              = var.enable_rmq_vm
  rmq_instance_group         = var.enable_rmq_vm ? try(data.terraform_remote_state.vms[0].outputs.rmq_instance_group_id, null) : null
  rmq_admin_domain           = var.rmq_admin_domain
  rmq_admin_port             = var.rmq_admin_port
}

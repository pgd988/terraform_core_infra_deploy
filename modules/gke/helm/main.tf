resource "helm_release" "ingress_nginx_default" {
  count = var.enable_helm ? 1 : 0

  name            = "ingress-nginx-default"
  chart           = "${path.module}/helm/default-ingress-nginx"
  namespace       = var.app_namespace
  cleanup_on_fail = true
  atomic          = true

  values = length(var.node_locations) > 0 ? [
    yamlencode({
      service = {
        zones = var.node_locations
      }
    })
  ] : []
}

resource "helm_release" "argocd" {
  count = var.enable_helm && var.enable_argocd ? 1 : 0

  name            = "argocd"
  repository      = "https://argoproj.github.io/argo-helm"
  chart           = "argo-cd"
  namespace       = var.argocd_namespace
  timeout         = 600
  cleanup_on_fail = true

  lifecycle {
    prevent_destroy = true
  }

  values = [
    file("${path.module}/helm/argocd/values.yaml"),
    yamlencode(merge(
      {
        global = {
          domain = var.argocd_domain
        }
      },
      var.argocd_ssh_key_ready ? {
        extraObjects = [
          {
            apiVersion = "argoproj.io/v1alpha1"
            kind       = "Application"
            metadata = {
              name      = "root-app"
              namespace = var.argocd_namespace
              annotations = {
                "helm.sh/hook" = "post-install,post-upgrade"
              }
            }
            spec = {
              project = "default"
              source = {
                repoURL        = var.argocd_git_repo_url != "" ? var.argocd_git_repo_url : "git@github.com:your-org/argocd-bootstrap.git"
                targetRevision = "main"
                path           = "CD/apps"
              }
              destination = {
                server    = "https://kubernetes.default.svc"
                namespace = var.argocd_namespace
              }
              syncPolicy = {
                automated = {
                  prune    = true
                  selfHeal = true
                }
              }
            }
          }
        ]
      } : {},
      (var.enable_argocd_oauth || var.enable_argocd_ci_account) ? {
        configs = {
          cm = merge(
            var.enable_argocd_oauth ? {
              url = "https://${var.argocd_domain}"
              "dex.config" = yamlencode({
                connectors = [
                  {
                    type = "google"
                    id   = "google"
                    name = "Google"
                    config = {
                      clientID      = var.argocd_oauth_client_id
                      clientSecret  = "$argocd-oauth-secret:clientSecret"
                      redirectURI   = "https://${var.argocd_domain}/api/dex/callback"
                      hostedDomains = [var.main_domain]
                    }
                  }
                ]
              })
            } : {},
            var.enable_argocd_ci_account ? {
              "accounts.${var.argocd_ci_account_name}" = "apiKey"
            } : {}
          )
          rbac = {
            "policy.default" = ""
            "policy.csv" = join("\n", concat(
              var.enable_argocd_oauth ? [for email in var.argocd_admin_emails : "g, ${email}, role:admin"] : [],
              var.enable_argocd_oauth ? [for email in var.argocd_viewers_emails : "g, ${email}, role:readonly"] : [],
              var.enable_argocd_ci_account ? [
                "p, role:${var.argocd_ci_account_name}, applications, get, */*, allow",
                "p, role:${var.argocd_ci_account_name}, applications, sync, */*, allow",
                "g, ${var.argocd_ci_account_name}, role:${var.argocd_ci_account_name}"
              ] : []
            ))
            scopes = "[email]"
          }
        }
      } : {}
    ))
  ]
}

resource "helm_release" "argo_rollouts" {
  count = var.enable_helm && var.enable_argocd ? 1 : 0

  name       = "argo-rollouts"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-rollouts"
  namespace  = var.argo_rollouts_namespace

  set {
    name  = "nodeSelector.env"
    value = var.node_selector_env
  }
}

resource "helm_release" "cluster_infra_mgmt" {
  count = var.enable_helm ? 1 : 0

  name      = "cluster-infra-mgmt"
  chart     = "${path.module}/helm/cluster-infra-mgmt"
  namespace = var.cluster_infra_mgmt_namespace

  set {
    name  = "appNamespace"
    value = var.app_namespace
  }

  set {
    name  = "developersGroup"
    value = can(regex("@", var.developers_group)) ? var.developers_group : "${var.developers_group}@${var.main_domain}"
  }

  set {
    name  = "devopsGroup"
    value = can(regex("@", var.devops_group)) ? var.devops_group : "${var.devops_group}@${var.main_domain}"
  }
}

module "otel_collector" {
  source = "./otel-collector"
  count  = var.enable_helm && var.enable_otel_collector ? 1 : 0

  project_id                 = var.project_id
  otel_sampling_percentage   = var.otel_sampling_percentage
  trace_latency_threshold_ms = var.trace_latency_threshold_ms
  enable_randomized_sampling = var.enable_randomized_sampling
  node_selector_env          = var.node_selector_env
  resources_requests_cpu     = var.otel_resources_requests_cpu
  resources_requests_memory  = var.otel_resources_requests_memory
  resources_limits_cpu       = var.otel_resources_limits_cpu
  resources_limits_memory    = var.otel_resources_limits_memory
}

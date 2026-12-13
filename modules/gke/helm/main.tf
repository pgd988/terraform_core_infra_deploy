locals {
  # External Secrets Operator (`external-secrets.io/v1`) authenticates to GCP Secret Manager
  # via GKE Workload Identity (`argocd-external-secrets` -> `argocd-secrets-sa`) and reconciles
  # native Kubernetes Secrets (`argocd-repo-creds` & `argocd-oauth-secret`) that ArgoCD and Dex
  # actually consume at runtime — with zero plaintext credentials ever entering Terraform state.
  argocd_eso_needed   = var.argocd_ssh_key_ready || (var.enable_argocd_oauth && var.argocd_oauth_ready)
  argocd_git_repo_url = var.argocd_git_repo_url != "" ? var.argocd_git_repo_url : "git@github.com:your-org/argocd-bootstrap.git"

  argocd_extra_objects = concat(
    local.argocd_eso_needed ? [
      {
        apiVersion = "external-secrets.io/v1"
        kind       = "SecretStore"
        metadata = {
          name      = "gcp-secret-manager"
          namespace = var.argocd_namespace
        }
        spec = {
          provider = {
            gcpsm = {
              projectID = var.project_id
              auth = {
                workloadIdentity = {
                  clusterLocation  = var.gke_cluster_location
                  clusterName      = var.gke_cluster_name
                  clusterProjectID = var.project_id
                  serviceAccountRef = {
                    name = var.argocd_external_secrets_ksa_name
                  }
                }
              }
            }
          }
        }
      }
    ] : [],
    var.argocd_ssh_key_ready ? [
      {
        apiVersion = "external-secrets.io/v1"
        kind       = "ExternalSecret"
        metadata = {
          name      = "argocd-repo-creds"
          namespace = var.argocd_namespace
        }
        spec = {
          refreshInterval = "1h"
          secretStoreRef = {
            name = "gcp-secret-manager"
            kind = "SecretStore"
          }
          target = {
            name           = "argocd-repo-creds"
            creationPolicy = "Owner"
            template = {
              type = "Opaque"
              metadata = {
                labels = {
                  "argocd.argoproj.io/secret-type" = "repo-creds"
                }
              }
              data = {
                type = "git"
                url  = dirname(local.argocd_git_repo_url)
                # Escaped for ArgoCD Helm chart's `tpl` pass so rendered YAML passes literal `{{ .sshPrivateKey }}` to ESO
                sshPrivateKey = "{{ \"{{ .sshPrivateKey }}\" }}"
              }
            }
          }
          data = [
            {
              secretKey = "sshPrivateKey"
              remoteRef = {
                key = var.argocd_ssh_secret_id
              }
            }
          ]
        }
      }
    ] : [],
    var.argocd_ssh_key_ready ? [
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
            repoURL        = local.argocd_git_repo_url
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
    ] : [],
    var.enable_argocd_oauth && var.argocd_oauth_ready ? [
      {
        apiVersion = "external-secrets.io/v1"
        kind       = "ExternalSecret"
        metadata = {
          name      = "argocd-oauth-secret"
          namespace = var.argocd_namespace
        }
        spec = {
          refreshInterval = "1h"
          secretStoreRef = {
            name = "gcp-secret-manager"
            kind = "SecretStore"
          }
          target = {
            name           = "argocd-oauth-secret"
            creationPolicy = "Owner"
            template = {
              type = "Opaque"
              metadata = {
                labels = {
                  "app.kubernetes.io/part-of" = "argocd"
                }
              }
            }
          }
          data = [
            {
              secretKey = "clientSecret"
              remoteRef = {
                key = var.argocd_oauth_secret_id
              }
            }
          ]
        }
      }
    ] : []
  )
}

resource "helm_release" "external_secrets" {
  count = var.enable_helm && (var.enable_external_secrets || var.enable_argocd) ? 1 : 0

  name             = "external-secrets"
  repository       = "https://charts.external-secrets.io"
  chart            = "external-secrets"
  version          = var.external_secrets_chart_version
  namespace        = "external-secrets"
  create_namespace = true
  cleanup_on_fail  = true

  set {
    name  = "installCRDs"
    value = "true"
  }

  set {
    name  = "nodeSelector.env"
    value = var.node_selector_env
  }

  set {
    name  = "webhook.nodeSelector.env"
    value = var.node_selector_env
  }

  set {
    name  = "certController.nodeSelector.env"
    value = var.node_selector_env
  }
}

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
  version         = var.argocd_chart_version
  namespace       = var.argocd_namespace
  timeout         = 600
  cleanup_on_fail = true

  lifecycle {
    prevent_destroy = true
  }

  depends_on = [helm_release.external_secrets]

  values = [
    file("${path.module}/helm/argocd/values.yaml"),
    yamlencode(merge(
      {
        global = {
          domain = var.argocd_domain
        }
      },
      length(local.argocd_extra_objects) > 0 ? {
        extraObjects = local.argocd_extra_objects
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
  version    = var.argo_rollouts_chart_version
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
    name  = "ingressNamespace"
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
  chart_version              = var.otel_collector_chart_version
  otel_sampling_percentage   = var.otel_sampling_percentage
  trace_latency_threshold_ms = var.trace_latency_threshold_ms
  enable_randomized_sampling = var.enable_randomized_sampling
  node_selector_env          = var.node_selector_env
  resources_requests_cpu     = var.otel_resources_requests_cpu
  resources_requests_memory  = var.otel_resources_requests_memory
  resources_limits_cpu       = var.otel_resources_limits_cpu
  resources_limits_memory    = var.otel_resources_limits_memory
}

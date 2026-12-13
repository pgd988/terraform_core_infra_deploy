resource "kubernetes_namespace_v1" "app_ns" {
  count = var.enable_internals ? 1 : 0

  metadata {
    name = var.app_namespace

    labels = {
      managed-by = "terraform"
    }
  }
}

resource "kubernetes_service_v1" "app_svc" {
  count = var.enable_internals ? 1 : 0

  metadata {
    name      = "app-backend-svc"
    namespace = kubernetes_namespace_v1.app_ns[0].metadata[0].name

    labels = {
      managed-by = "terraform"
    }

    annotations = {
      "cloud.google.com/neg" = jsonencode(merge(
        {
          "exposed_ports" = {
            "80" = { "name" = "app-backend-neg" }
          }
        },
        length(var.node_locations) > 0 ? { "zones" = var.node_locations } : {}
      ))
    }
  }

  spec {
    selector = {
      app = "example-app"
    }

    port {
      port        = 80
      target_port = 8080
    }

    type = "ClusterIP"
  }

  lifecycle {
    ignore_changes = [
      metadata[0].annotations["cloud.google.com/neg-status"],
    ]
  }
}

resource "kubernetes_namespace_v1" "argocd_ns" {
  count = var.enable_internals && var.enable_argocd ? 1 : 0

  metadata {
    name = "argocd"

    labels = {
      managed-by = "terraform"
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "kubernetes_service_v1" "argocd_server_svc" {
  count = var.enable_internals && var.enable_argocd ? 1 : 0

  metadata {
    name      = "argocd-server-neg-svc"
    namespace = kubernetes_namespace_v1.argocd_ns[0].metadata[0].name

    labels = {
      managed-by = "terraform"
    }

    annotations = {
      "cloud.google.com/neg" = jsonencode(merge(
        {
          "exposed_ports" = {
            "8080" = { "name" = "argocd-server-neg" }
          }
        },
        length(var.node_locations) > 0 ? { "zones" = var.node_locations } : {}
      ))
    }
  }

  spec {
    selector = {
      "app.kubernetes.io/name" = "argocd-server"
    }

    port {
      port        = 8080
      target_port = 8080
    }

    type = "ClusterIP"
  }

  lifecycle {
    ignore_changes = [
      metadata[0].annotations["cloud.google.com/neg-status"],
    ]
  }
}

resource "kubernetes_namespace_v1" "argo_rollouts_ns" {
  count = var.enable_internals && var.enable_argocd ? 1 : 0

  metadata {
    name = "argo-rollouts"

    labels = {
      managed-by = "terraform"
    }
  }
}

# ==============================================================================
# Zero-State-Secret ArgoCD Credential Architecture (GSM Containers + CSI + WIF)
#
# Terraform provisions ONLY empty Secret Manager containers and a least-privilege
# Workload Identity Service Account. Secret payloads are added out-of-band and
# synced at runtime by the GKE Secret Manager CSI Driver (SecretProviderClass)
# so private keys and OAuth client secrets NEVER enter Terraform state.
# ==============================================================================

resource "google_secret_manager_secret" "argocd_ssh_key" {
  count     = var.enable_argocd ? 1 : 0
  project   = var.project_id
  secret_id = "argocd-git-ssh-key"
  labels    = var.labels

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret" "argocd_oauth_client_secret" {
  count     = var.enable_argocd && var.enable_argocd_oauth ? 1 : 0
  project   = var.project_id
  secret_id = "argocd-oauth-client-secret"
  labels    = var.labels

  replication {
    auto {}
  }
}

resource "google_service_account" "argocd_secrets_sa" {
  count        = var.enable_argocd ? 1 : 0
  project      = var.project_id
  account_id   = "argocd-secrets-sa"
  display_name = "ArgoCD Secret Manager CSI Service Account"
  description  = "Least-privilege SA used by ArgoCD pods via GKE Workload Identity to mount secrets from GSM"
}

resource "google_secret_manager_secret_iam_member" "argocd_ssh_key_accessor" {
  count     = var.enable_argocd ? 1 : 0
  project   = var.project_id
  secret_id = google_secret_manager_secret.argocd_ssh_key[0].secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.argocd_secrets_sa[0].email}"
}

resource "google_secret_manager_secret_iam_member" "argocd_oauth_secret_accessor" {
  count     = var.enable_argocd && var.enable_argocd_oauth ? 1 : 0
  project   = var.project_id
  secret_id = google_secret_manager_secret.argocd_oauth_client_secret[0].secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.argocd_secrets_sa[0].email}"
}

resource "google_service_account_iam_member" "argocd_workload_identity" {
  for_each = var.enable_argocd ? toset([
    "argocd-repo-server",
    "argocd-server",
    "argocd-dex-server"
  ]) : toset([])

  service_account_id = google_service_account.argocd_secrets_sa[0].name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[argocd/${each.key}]"
}

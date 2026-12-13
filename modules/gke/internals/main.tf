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

resource "google_secret_manager_secret" "argocd_ssh_key" {
  count     = var.enable_argocd ? 1 : 0
  secret_id = "argocd-git-ssh-key"
  labels    = var.labels

  replication {
    auto {}
  }
}

data "google_secret_manager_secret_version" "argocd_ssh_key_version" {
  count   = var.enable_argocd && var.argocd_ssh_key_ready ? 1 : 0
  secret  = google_secret_manager_secret.argocd_ssh_key[0].secret_id
  version = "latest"
}

resource "kubernetes_secret_v1" "argocd_repo_creds" {
  count = var.enable_internals && var.enable_argocd && var.argocd_ssh_key_ready ? 1 : 0

  metadata {
    name      = "argocd-repo-creds"
    namespace = kubernetes_namespace_v1.argocd_ns[0].metadata[0].name
    labels = {
      "argocd.argoproj.io/secret-type" = "repo-creds"
      managed-by                       = "terraform"
    }
  }

  data = {
    type          = "git"
    url           = dirname(var.argocd_git_repo_url)
    sshPrivateKey = data.google_secret_manager_secret_version.argocd_ssh_key_version[0].secret_data
  }
}

data "google_secret_manager_secret_version" "argocd_oauth_client_secret_version" {
  count   = var.enable_argocd && var.argocd_oauth_ready ? 1 : 0
  secret  = "argocd-oauth-client-secret"
  version = "latest"
}

resource "kubernetes_secret_v1" "argocd_oauth_secret" {
  count = var.enable_internals && var.enable_argocd && var.argocd_oauth_ready ? 1 : 0

  metadata {
    name      = "argocd-oauth-secret"
    namespace = kubernetes_namespace_v1.argocd_ns[0].metadata[0].name
    labels = {
      "app.kubernetes.io/part-of" = "argocd"
      managed-by                  = "terraform"
    }
  }

  data = {
    clientSecret = data.google_secret_manager_secret_version.argocd_oauth_client_secret_version[0].secret_data
  }
}

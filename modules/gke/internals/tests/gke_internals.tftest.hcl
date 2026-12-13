mock_provider "google" {}
mock_provider "kubernetes" {}

variables {
  project_id          = "example-project-id"
  enable_internals    = true
  enable_argocd       = true
  enable_argocd_oauth = true
  app_namespace       = "app-namespace"
  node_locations      = ["europe-west1-b", "europe-west1-c", "europe-west1-d"]
}

run "verify_zero_state_secret_argocd_architecture" {
  command = plan

  assert {
    condition     = kubernetes_namespace_v1.app_ns[0].metadata[0].name == "app-namespace"
    error_message = "Application namespace must be created."
  }

  assert {
    condition     = google_secret_manager_secret.argocd_ssh_key[0].secret_id == "argocd-git-ssh-key"
    error_message = "Empty GSM container for ArgoCD Git SSH key must be created."
  }

  assert {
    condition     = google_secret_manager_secret.argocd_oauth_client_secret[0].secret_id == "argocd-oauth-client-secret"
    error_message = "Empty GSM container for ArgoCD OAuth secret must be created when enable_argocd_oauth is true."
  }

  assert {
    condition     = google_service_account.argocd_secrets_sa[0].account_id == "argocd-secrets-sa"
    error_message = "Least-privilege argocd-secrets-sa must be created."
  }

  assert {
    condition     = google_secret_manager_secret_iam_member.argocd_ssh_key_accessor[0].role == "roles/secretmanager.secretAccessor"
    error_message = "argocd-secrets-sa must receive resource-level secretAccessor on argocd-git-ssh-key."
  }

  assert {
    condition     = length(google_service_account_iam_member.argocd_workload_identity) == 3
    error_message = "Workload Identity bindings must be created for argocd-repo-server, argocd-server, and argocd-dex-server."
  }

  assert {
    condition     = google_service_account_iam_member.argocd_workload_identity["argocd-repo-server"].member == "serviceAccount:example-project-id.svc.id.goog[argocd/argocd-repo-server]"
    error_message = "argocd-repo-server KSA must bind to argocd-secrets-sa via Workload Identity."
  }
}

run "verify_argocd_disabled" {
  command = plan

  variables {
    enable_argocd       = false
    enable_argocd_oauth = false
  }

  assert {
    condition     = length(google_secret_manager_secret.argocd_ssh_key) == 0
    error_message = "ArgoCD GSM secret containers must not be created when enable_argocd is false."
  }

  assert {
    condition     = length(google_service_account.argocd_secrets_sa) == 0
    error_message = "argocd-secrets-sa must not be created when enable_argocd is false."
  }
}

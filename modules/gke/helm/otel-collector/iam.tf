resource "kubernetes_namespace_v1" "opentelemetry" {
  metadata {
    name = "opentelemetry"
    labels = {
      managed-by = "terraform"
    }
  }
}

resource "google_service_account" "otel_collector_sa" {
  account_id   = "otel-collector-sa"
  display_name = "OpenTelemetry Collector Service Account"
  project      = var.project_id
}

resource "google_project_iam_member" "otel_collector_trace_agent" {
  project = var.project_id
  role    = "roles/cloudtrace.agent"
  member  = "serviceAccount:${google_service_account.otel_collector_sa.email}"
}

resource "kubernetes_service_account_v1" "otel_collector" {
  metadata {
    name      = "otel-collector"
    namespace = kubernetes_namespace_v1.opentelemetry.metadata[0].name
    labels = {
      managed-by = "terraform"
    }
    annotations = {
      "iam.gke.io/gcp-service-account" = google_service_account.otel_collector_sa.email
    }
  }

  depends_on = [kubernetes_namespace_v1.opentelemetry]
}

resource "google_service_account_iam_member" "otel_collector_workload_identity" {
  service_account_id = google_service_account.otel_collector_sa.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[${kubernetes_namespace_v1.opentelemetry.metadata[0].name}/${kubernetes_service_account_v1.otel_collector.metadata[0].name}]"
}

resource "kubernetes_cluster_role_v1" "otel_collector" {
  metadata {
    name = "otel-collector"
    labels = {
      managed-by = "terraform"
    }
  }

  rule {
    api_groups = [""]
    resources  = ["pods", "namespaces", "nodes"]
    verbs      = ["get", "watch", "list"]
  }

  rule {
    api_groups = ["apps"]
    resources  = ["replicasets"]
    verbs      = ["get", "watch", "list"]
  }
}

resource "kubernetes_cluster_role_binding_v1" "otel_collector" {
  metadata {
    name = "otel-collector"
    labels = {
      managed-by = "terraform"
    }
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role_v1.otel_collector.metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account_v1.otel_collector.metadata[0].name
    namespace = kubernetes_namespace_v1.opentelemetry.metadata[0].name
  }
}

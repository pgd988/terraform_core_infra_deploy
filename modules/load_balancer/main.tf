# ==========================================
# Google-Managed SSL Certificate (Zero Private Keys in Terraform State)
# ==========================================

locals {
  gke_zones = length(var.neg_zones) > 0 ? var.neg_zones : [var.zone]

  has_any_backend = var.enable_helm || var.enable_argocd || var.enable_rmq_vm
  lb_enabled      = var.create_lb && local.has_any_backend

  ssl_domains = sort(distinct(compact(concat(
    [var.main_domain],
    var.enable_argocd ? [var.argocd_domain] : [],
    var.enable_rmq_vm ? [var.rmq_admin_domain] : [],
    var.additional_ssl_domains
  ))))

  # Deterministic domain-keyed suffix prevents GCP 409 alreadyExists deadlocks
  # when create_before_destroy replaces the managed cert on domain list changes.
  ssl_cert_hash   = substr(sha256(join(",", local.ssl_domains)), 0, 8)
  ssl_cert_prefix = trimsuffix(substr(var.lb_name, 0, min(length(var.lb_name), 48)), "-")

  # Select default backend across whichever backend is enabled so enable_helm = false never crashes url_map[0]
  default_backend_service_id = (
    var.enable_helm ? google_compute_backend_service.ingress_nginx_backend[0].id : (
      var.enable_argocd ? google_compute_backend_service.argocd_backend[0].id : (
        var.enable_rmq_vm ? google_compute_backend_service.rabbitmq_backend[0].id : null
      )
    )
  )
}

resource "google_compute_managed_ssl_certificate" "default" {
  count   = local.lb_enabled ? 1 : 0
  project = var.project_id
  name    = "${local.ssl_cert_prefix}-cert-${local.ssl_cert_hash}"

  managed {
    domains = local.ssl_domains
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_ssl_policy" "default" {
  count           = local.lb_enabled ? 1 : 0
  project         = var.project_id
  name            = "${local.ssl_cert_prefix}-ssl-policy"
  description     = "Enforces minimum ${var.ssl_policy_min_tls_version} (${var.ssl_policy_profile} profile) on the HTTPS Load Balancer"
  profile         = var.ssl_policy_profile
  min_tls_version = var.ssl_policy_min_tls_version

  lifecycle {
    precondition {
      condition     = var.ssl_policy_min_tls_version != "TLS_1_3" || var.ssl_policy_profile == "RESTRICTED"
      error_message = "GCP requires ssl_policy_profile = \"RESTRICTED\" when ssl_policy_min_tls_version = \"TLS_1_3\"."
    }
  }
}

# ==========================================
# Load Balancer Components
# ==========================================

resource "google_compute_global_address" "lb_ip" {
  count       = local.lb_enabled ? 1 : 0
  project     = var.project_id
  name        = "classic-https-lb-ip"
  description = "Static Global External IP for the Classic HTTPS Load Balancer"
}

resource "google_compute_health_check" "tcp_health_check" {
  count              = local.lb_enabled && (var.enable_helm || var.enable_argocd) ? 1 : 0
  project            = var.project_id
  name               = "gke-app-tcp-health-check"
  check_interval_sec = 5
  timeout_sec        = 5

  tcp_health_check {
    port_specification = "USE_SERVING_PORT"
  }
}

resource "google_compute_target_https_proxy" "https_proxy" {
  count            = local.lb_enabled ? 1 : 0
  project          = var.project_id
  name             = "app-https-proxy"
  url_map          = google_compute_url_map.url_map[0].id
  ssl_certificates = [google_compute_managed_ssl_certificate.default[0].id]
  ssl_policy       = google_compute_ssl_policy.default[0].id
}

resource "google_compute_global_forwarding_rule" "https_forwarding_rule" {
  count                 = local.lb_enabled ? 1 : 0
  project               = var.project_id
  name                  = "app-https-forwarding-rule"
  target                = google_compute_target_https_proxy.https_proxy[0].id
  port_range            = "443"
  ip_address            = google_compute_global_address.lb_ip[0].id
  load_balancing_scheme = "EXTERNAL"
}

# ==========================================
# Multi-Zone NEG Backends & Declarative Routing
# ==========================================

resource "google_compute_backend_service" "ingress_nginx_backend" {
  count                 = var.create_lb && var.enable_helm ? 1 : 0
  project               = var.project_id
  name                  = "ingress-nginx-backend-service"
  protocol              = "HTTP"
  port_name             = "http"
  load_balancing_scheme = "EXTERNAL"
  health_checks         = [google_compute_health_check.tcp_health_check[0].id]

  dynamic "backend" {
    for_each = local.gke_zones
    content {
      group                 = "projects/${var.project_id}/zones/${backend.value}/networkEndpointGroups/ingress-nginx-neg-v2"
      balancing_mode        = "RATE"
      max_rate_per_endpoint = 100
    }
  }
}

resource "google_compute_backend_service" "argocd_backend" {
  count                 = var.create_lb && var.enable_argocd ? 1 : 0
  project               = var.project_id
  name                  = "argocd-backend-service"
  protocol              = "HTTP"
  port_name             = "http"
  load_balancing_scheme = "EXTERNAL"
  health_checks         = [google_compute_health_check.tcp_health_check[0].id]

  dynamic "backend" {
    for_each = local.gke_zones
    content {
      group                 = "projects/${var.project_id}/zones/${backend.value}/networkEndpointGroups/argocd-server-neg"
      balancing_mode        = "RATE"
      max_rate_per_endpoint = 100
    }
  }
}

resource "google_compute_health_check" "rabbitmq_health_check" {
  count              = var.create_lb && var.enable_rmq_vm ? 1 : 0
  project            = var.project_id
  name               = "rabbitmq-admin-health-check"
  check_interval_sec = 5
  timeout_sec        = 5

  http_health_check {
    port = var.rmq_admin_port
  }
}

resource "google_compute_backend_service" "rabbitmq_backend" {
  count                 = var.create_lb && var.enable_rmq_vm ? 1 : 0
  project               = var.project_id
  name                  = "rabbitmq-backend-service"
  protocol              = "HTTP"
  port_name             = "http"
  load_balancing_scheme = "EXTERNAL"
  health_checks         = [google_compute_health_check.rabbitmq_health_check[0].id]

  backend {
    group          = var.rmq_instance_group
    balancing_mode = "UTILIZATION"
  }
}

resource "google_compute_url_map" "url_map" {
  count           = local.lb_enabled ? 1 : 0
  project         = var.project_id
  name            = var.lb_name
  default_service = local.default_backend_service_id

  dynamic "host_rule" {
    for_each = var.enable_argocd ? [1] : []
    content {
      hosts        = [var.argocd_domain]
      path_matcher = "argocd"
    }
  }

  dynamic "path_matcher" {
    for_each = var.enable_argocd ? [1] : []
    content {
      name            = "argocd"
      default_service = google_compute_backend_service.argocd_backend[0].id
    }
  }

  dynamic "host_rule" {
    for_each = var.enable_rmq_vm ? [1] : []
    content {
      hosts        = [var.rmq_admin_domain]
      path_matcher = "rabbitmq"
    }
  }

  dynamic "path_matcher" {
    for_each = var.enable_rmq_vm ? [1] : []
    content {
      name            = "rabbitmq"
      default_service = google_compute_backend_service.rabbitmq_backend[0].id
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

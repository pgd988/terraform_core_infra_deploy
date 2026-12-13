# ==========================================
# SSL Certificate Generation (Self-Signed Template)
# ==========================================

resource "tls_private_key" "lb_key" {
  count     = var.create_lb ? 1 : 0
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "tls_self_signed_cert" "lb_cert" {
  count           = var.create_lb ? 1 : 0
  private_key_pem = tls_private_key.lb_key[0].private_key_pem

  subject {
    common_name         = var.main_domain
    organization        = "Example Organization"
    organizational_unit = var.lb_cert_trigger
  }

  validity_period_hours = 8760

  allowed_uses = [
    "key_encipherment",
    "digital_signature",
    "server_auth",
  ]
}

resource "google_compute_ssl_certificate" "default" {
  count       = var.create_lb ? 1 : 0
  project     = var.project_id
  name        = "self-signed-lb-cert"
  description = "Self-signed certificate for the Classic HTTPS Load Balancer"
  private_key = tls_private_key.lb_key[0].private_key_pem
  certificate = tls_self_signed_cert.lb_cert[0].cert_pem
}

# ==========================================
# Load Balancer Components
# ==========================================

resource "google_compute_global_address" "lb_ip" {
  count       = var.create_lb ? 1 : 0
  project     = var.project_id
  name        = "classic-https-lb-ip"
  description = "Static Global External IP for the Classic HTTPS Load Balancer"
}

resource "google_compute_health_check" "tcp_health_check" {
  count              = var.create_lb ? 1 : 0
  project            = var.project_id
  name               = "gke-app-tcp-health-check"
  check_interval_sec = 5
  timeout_sec        = 5

  tcp_health_check {
    port_specification = "USE_SERVING_PORT"
  }
}

resource "google_compute_target_https_proxy" "https_proxy" {
  count            = var.create_lb ? 1 : 0
  project          = var.project_id
  name             = "app-https-proxy"
  url_map          = google_compute_url_map.url_map[0].id
  ssl_certificates = [google_compute_ssl_certificate.default[0].id]
}

resource "google_compute_global_forwarding_rule" "https_forwarding_rule" {
  count                 = var.create_lb ? 1 : 0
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

locals {
  gke_zones = length(var.neg_zones) > 0 ? var.neg_zones : [var.zone]
}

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
  count           = var.create_lb && var.enable_helm ? 1 : 0
  project         = var.project_id
  name            = var.lb_name
  default_service = google_compute_backend_service.ingress_nginx_backend[0].id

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

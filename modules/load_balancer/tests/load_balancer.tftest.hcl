mock_provider "google" {}

variables {
  project_id  = "example-project-id"
  zone        = "europe-west1-b"
  neg_zones   = ["europe-west1-b", "europe-west1-c", "europe-west1-d"]
  main_domain = "example.com"
}

run "verify_managed_ssl_certificate_domains_and_hashed_name" {
  command = plan

  variables {
    enable_argocd          = true
    argocd_domain          = "acd.example.com"
    enable_rmq_vm          = true
    rmq_admin_domain       = "rmq.example.com"
    rmq_instance_group     = "projects/example-project-id/zones/europe-west1-b/instanceGroups/rmq-vm-ig"
    additional_ssl_domains = ["api.example.com"]
  }

  assert {
    condition     = length(google_compute_managed_ssl_certificate.default) == 1
    error_message = "Google-managed SSL certificate must be provisioned when create_lb is true."
  }

  assert {
    condition     = can(regex("^app-url-map-cert-[0-9a-f]{8}$", google_compute_managed_ssl_certificate.default[0].name))
    error_message = "Managed SSL certificate name must include an 8-char hex hash suffix to prevent 409 deadlocks under create_before_destroy."
  }

  assert {
    condition     = contains(google_compute_managed_ssl_certificate.default[0].managed[0].domains, "example.com")
    error_message = "Managed SSL certificate must include main_domain."
  }

  assert {
    condition     = contains(google_compute_managed_ssl_certificate.default[0].managed[0].domains, "acd.example.com")
    error_message = "Managed SSL certificate must include argocd_domain when enable_argocd is true."
  }

  assert {
    condition     = contains(google_compute_managed_ssl_certificate.default[0].managed[0].domains, "rmq.example.com")
    error_message = "Managed SSL certificate must include rmq_admin_domain when enable_rmq_vm is true."
  }

  assert {
    condition     = contains(google_compute_managed_ssl_certificate.default[0].managed[0].domains, "api.example.com")
    error_message = "Managed SSL certificate must include additional_ssl_domains."
  }

  assert {
    condition     = length(google_compute_target_https_proxy.https_proxy[0].ssl_certificates) == 1
    error_message = "HTTPS proxy must attach the Google-managed SSL certificate."
  }

  assert {
    condition     = google_compute_ssl_policy.default[0].min_tls_version == "TLS_1_2"
    error_message = "SSL policy must default min_tls_version to TLS_1_2."
  }

  assert {
    condition     = google_compute_ssl_policy.default[0].profile == "MODERN"
    error_message = "SSL policy must default profile to MODERN."
  }
}

run "verify_domain_change_rotates_certificate_name" {
  command = plan

  variables {
    additional_ssl_domains = ["v2.example.com"]
  }

  assert {
    condition     = google_compute_managed_ssl_certificate.default[0].name != run.verify_managed_ssl_certificate_domains_and_hashed_name.ssl_certificate_name
    error_message = "Changing the domain set must produce a distinct managed SSL certificate name to avoid GCP 409 alreadyExists deadlocks."
  }
}

run "verify_disabled_when_create_lb_false" {
  command = plan

  variables {
    create_lb = false
  }

  assert {
    condition     = length(google_compute_managed_ssl_certificate.default) == 0
    error_message = "No managed SSL certificate should be created when create_lb is false."
  }

  assert {
    condition     = length(google_compute_ssl_policy.default) == 0
    error_message = "No SSL policy should be created when create_lb is false."
  }
}

run "reject_legacy_tls_1_0" {
  command = plan

  variables {
    ssl_policy_min_tls_version = "TLS_1_0"
  }

  expect_failures = [
    var.ssl_policy_min_tls_version,
  ]
}

run "reject_legacy_compatible_profile" {
  command = plan

  variables {
    ssl_policy_profile = "COMPATIBLE"
  }

  expect_failures = [
    var.ssl_policy_profile,
  ]
}

run "reject_tls_1_3_without_restricted_profile" {
  command = plan

  variables {
    ssl_policy_profile         = "MODERN"
    ssl_policy_min_tls_version = "TLS_1_3"
  }

  expect_failures = [
    google_compute_ssl_policy.default,
  ]
}

run "verify_argocd_only_when_enable_helm_false" {
  command = plan

  variables {
    enable_helm   = false
    enable_argocd = true
    argocd_domain = "acd.example.com"
  }

  assert {
    condition     = length(google_compute_url_map.url_map) == 1
    error_message = "URL map must still be created when enable_helm is false and another backend (ArgoCD) is enabled."
  }

  assert {
    condition     = length(google_compute_target_https_proxy.https_proxy) == 1
    error_message = "HTTPS proxy must attach cleanly without url_map[0] index crash when enable_helm is false."
  }
}

run "verify_no_crash_when_all_backends_disabled" {
  command = plan

  variables {
    create_lb     = true
    enable_helm   = false
    enable_argocd = false
    enable_rmq_vm = false
  }

  assert {
    condition     = length(google_compute_url_map.url_map) == 0 && length(google_compute_target_https_proxy.https_proxy) == 0
    error_message = "LB resources must cleanly scale to 0 without index crashes when all backends are disabled."
  }
}

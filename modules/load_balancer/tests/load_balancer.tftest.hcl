mock_provider "google" {}

variables {
  project_id  = "example-project-id"
  zone        = "europe-west1-b"
  neg_zones   = ["europe-west1-b", "europe-west1-c", "europe-west1-d"]
  main_domain = "example.com"
}

run "verify_managed_ssl_certificate_domains" {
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
}

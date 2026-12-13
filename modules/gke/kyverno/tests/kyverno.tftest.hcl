mock_provider "helm" {}

variables {
  enable_kyverno = true
}

run "verify_kyverno_pinned_chart_and_audit_default" {
  command = plan

  assert {
    condition     = helm_release.kyverno[0].version == "3.9.2"
    error_message = "Kyverno Helm chart version must be explicitly pinned."
  }

  assert {
    condition     = one([for s in helm_release.kyverno_policies[0].set : s.value if s.name == "mode"]) == "Audit"
    error_message = "Kyverno policies must default to Audit mode (TitleCase)."
  }
}

run "verify_kyverno_mode_case_normalization" {
  command = plan

  variables {
    kyverno_mode = "enforce"
  }

  assert {
    condition     = one([for s in helm_release.kyverno_policies[0].set : s.value if s.name == "mode"]) == "Enforce"
    error_message = "Lowercase kyverno_mode input must normalize to TitleCase Enforce for Kyverno v1."
  }
}

run "reject_invalid_kyverno_mode" {
  command = plan

  variables {
    kyverno_mode = "warn"
  }

  expect_failures = [
    var.kyverno_mode,
  ]
}

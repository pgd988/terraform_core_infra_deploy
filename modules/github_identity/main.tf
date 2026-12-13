locals {
  sanitized_owner = replace(replace(replace(var.github_owner, "^(https?://[^/]+/|git@[^:]+:)", ""), "\\.git$", ""), "^/+", "")
  sanitized_repos = [
    for r in var.github_repositories :
    replace(replace(replace(r, "^(https?://[^/]+/|git@[^:]+:)", ""), "\\.git$", ""), "^/+", "")
  ]

  # Default CEL attribute condition strictly enforces GitHub org/owner isolation on multi-tenant github.com.
  # When github_owner_id is provided, it also pins the immutable numeric GitHub owner ID to defend against org renames.
  owner_condition = var.github_owner_id != null && var.github_owner_id != "" ? (
    "assertion.repository_owner == \"${local.sanitized_owner}\" && assertion.repository_owner_id == \"${var.github_owner_id}\""
    ) : (
    "assertion.repository_owner == \"${local.sanitized_owner}\""
  )

  repo_condition = length(local.sanitized_repos) > 0 && var.restrict_provider_to_repositories ? (
    " && (${join(" || ", [for r in local.sanitized_repos : "assertion.repository == \"${r}\""])})"
  ) : ""

  default_condition   = "${local.owner_condition}${local.repo_condition}"
  attribute_condition = var.attribute_condition != null ? var.attribute_condition : local.default_condition
  clean_issuer_uri    = trimsuffix(var.oidc_issuer_uri, "/")
}

resource "google_iam_workload_identity_pool" "github_pool" {
  project                   = var.project_id
  workload_identity_pool_id = var.pool_id
  display_name              = "GitHub Actions Pool"
  description               = "Workload Identity Pool for keyless GitHub Actions OIDC authentication"
}

resource "google_iam_workload_identity_pool_provider" "github_provider" {
  project                            = var.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.github_pool.workload_identity_pool_id
  workload_identity_pool_provider_id = var.provider_id
  display_name                       = "GitHub Actions OIDC Provider"
  description                        = "OIDC Identity Provider for GitHub Actions workflows"

  attribute_mapping = {
    "google.subject"                = "assertion.sub"
    "attribute.actor"               = "assertion.actor"
    "attribute.aud"                 = "assertion.aud"
    "attribute.repository"          = "assertion.repository"
    "attribute.repository_owner"    = "assertion.repository_owner"
    "attribute.repository_owner_id" = "assertion.repository_owner_id"
    "attribute.ref"                 = "assertion.ref"
    "attribute.environment"         = "assertion.environment"
    "attribute.workflow_ref"        = "assertion.workflow_ref"
  }

  attribute_condition = local.attribute_condition

  oidc {
    issuer_uri        = local.clean_issuer_uri
    allowed_audiences = var.allowed_audiences
  }
}

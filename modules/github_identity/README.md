# GitHub Actions Workload Identity Federation Module

Provisions a GCP Workload Identity Pool and OIDC Provider for **keyless** authentication from GitHub Actions (`https://token.actions.githubusercontent.com`), eliminating long-lived Service Account JSON keys.

## Security Defaults

- Enforces a CEL `attribute_condition` restricting tokens strictly to `var.github_owner` (and optionally the immutable numeric `var.github_owner_id` and an explicit `var.github_repositories` allow-list).
- Maps `repository`, `repository_owner`, `repository_owner_id`, `ref`, `environment`, and `workflow_ref` claims for fine-grained IAM `principalSet://` bindings.

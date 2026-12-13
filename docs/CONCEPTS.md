# Architecture Concepts & Guardrails

This document summarizes the architectural patterns and security conventions used across this multi-state GCP Terraform template.

---

## 1. Keyless GitHub Actions Workload Identity Federation (WIF)

- **Workload Identity Pool & OIDC Provider** (`modules/github_identity`): Establishes trust with `https://token.actions.githubusercontent.com`, eliminating long-lived Service Account JSON keys.
- **Attribute Condition (CEL)**: Restricts token exchange on multi-tenant `github.com` strictly to `assertion.repository_owner == "<your-org>"` (and optionally pins the immutable numeric `assertion.repository_owner_id` to defend against organization rename attacks).
- **PrincipalSet Bindings**: Infrastructure workflows bind via `attribute.repository/<owner>/<infra-repo>`, while application workflows (e.g., Docker image builds) bind via `attribute.repository_owner/<owner>`.

---

## 2. Two-Tier Service Account Impersonation

- **CI Entrypoint SA (`github-actions-tf`)**: Assumed directly via WIF. Holds only Terraform remote-state GCS object permissions and `roles/iam.serviceAccountTokenCreator` on `terraform-admin`.
- **Administrator SA (`terraform-admin`)**: Holds project infrastructure roles and is impersonated exclusively during Terraform runs via `GOOGLE_IMPERSONATE_SERVICE_ACCOUNT`, producing short-lived tokens (max 1 hour).

---

## 3. Multi-State Isolation & Dynamic Backend Prefixing

- **Day-0 Bootstrap (`bootstrap/`)**: Solves the chicken-and-egg problem by creating the hardened GCS state bucket locally, then migrating bootstrap state via `terraform init -migrate-state`.
- **Topological Layer Decomposition (`deploy/00-*` through `deploy/14-*`)**: Reduces blast radius, avoids lock contention, and allows independent incremental changes.
- **Dynamic Prefixes**: `deploy/init.sh` and `deploy/runner.sh` compute `terraform/state/deploy/<layer>` automatically from `STATE_BUCKET` / `deploy/common.tfvars`.

---

## 4. Storage & Secret Hygiene Defaults

- **Cloud Storage (`modules/cloud_storage`)**: Enforces Uniform Bucket-Level Access (UBLA), `public_access_prevention = "enforced"`, object versioning, 7-day soft delete, optional CMEK, and additive `google_storage_bucket_iam_member` bindings.
- **Secret Manager (`modules/secret_manager`)**: Terraform provisions **empty secret containers** and IAM `secretAccessor` bindings only; secret payloads are added out-of-band (GCP Console / CLI) so plaintext credentials never enter Terraform state.
- **Template Sanitization**: Only `*.tfvars.example` files are committed. Real `*.tfvars`, `*.tfstate*`, `*tfplan*`, and key material are gitignored and actively rejected by `scripts/check_leaks.sh` and Trivy secret scanning in GitHub Actions.

---

## 5. Multi-Zone GKE Standalone NEGs & GitOps Guardrails

- **Multi-Zone NEG Annotations**: On multi-zonal GKE clusters, services exposed to the Global HTTPS Load Balancer MUST include `"zones": [...]` in `cloud.google.com/neg` so NEGs exist in every node zone referenced by backend services.
- **Saved-Plan Token Expiry Handling**: Kubernetes and Helm providers serialize short-lived GCP OAuth2 tokens inside saved `tfplan` files. `deploy/runner.sh` detects `09-gke` plans older than 30 minutes and regenerates them automatically before apply.
- **Read-Only `kubectl` Convention**: Treat `kubectl` as read-only for inspection (`get`, `describe`, `logs`) and manage cluster changes declaratively via Terraform and ArgoCD GitOps.

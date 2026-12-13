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

## 3. Multi-State Isolation, Provider Separation & Supply-Chain Pinning

- **Day-0 Bootstrap (`bootstrap/`)**: Solves the chicken-and-egg problem by creating the hardened GCS state bucket locally, then migrating bootstrap state via `terraform init -migrate-state`.
- **Topological Layer Decomposition (`deploy/00-*` through `deploy/15-*`)**: Reduces blast radius, avoids lock contention, and allows independent incremental changes.
- **No Provider-in-Same-State Anti-Pattern**: GKE cluster provisioning (`deploy/09-gke/`, GCP provider only) is isolated from in-cluster Kubernetes/Helm add-ons (`deploy/10-gke-addons/`), which reads cluster endpoint and CA certificate from `09-gke` remote state — guaranteeing clean greenfield applies without stale-token workarounds.
- **Committed Root Lockfiles, `-lockfile=readonly` & No Automatic Upgrades**: Every root module (`bootstrap/`, `deploy/00-*`–`15-*`, `modules/org_policies/`) commits a cross-platform `.terraform.lock.hcl` (`linux_amd64`, `darwin_arm64`, `darwin_amd64`). All `terraform init` calls in CI, `deploy/init.sh`, `deploy/runner.sh`, and root tests enforce `-lockfile=readonly` with zero automatic `-upgrade` runs (`deploy/init.sh` explicitly rejects `-upgrade`). Provider upgrades are performed only intentionally via `terraform init -upgrade && terraform providers lock -platform=linux_amd64 -platform=darwin_arm64 -platform=darwin_amd64` and reviewed in PRs. All Terraform configs require `>= 1.7.0` (matching `mock_provider` unit tests), bound providers with pessimistic constraints (`~> 6.15`, `~> 3.6`, `~> 2.23`, `~> 2.11`), and pin every remote Helm chart (`argo-cd`, `argo-rollouts`, `kyverno`, `opentelemetry-collector`).
- **Hardened CI Supply Chain**: `.github/workflows/terraform.yml` pins every third-party GitHub Action to an immutable 40-character commit SHA and enforces `terraform fmt -check`, `scripts/check_leaks.sh`, Trivy secret + IaC misconfiguration (`HIGH,CRITICAL`) scans, TFLint (`.tflint.hcl` + Google ruleset), `-lockfile=readonly` validation, and offline `terraform test` runs.
- **Dynamic Prefixes**: `deploy/init.sh` and `deploy/runner.sh` compute `terraform/state/deploy/<layer>` automatically from `STATE_BUCKET` / `deploy/common.tfvars`.

---

## 4. Storage & Zero-State-Secret Hygiene

- **Cloud Storage (`modules/cloud_storage`)**: Enforces Uniform Bucket-Level Access (UBLA), `public_access_prevention = "enforced"`, object versioning, 7-day soft delete, optional CMEK, and additive `google_storage_bucket_iam_member` bindings.
- **Zero Plaintext Secrets in Terraform State (Where Provider Supports It)**:
  - **Secret Manager & ArgoCD (`modules/secret_manager`, `modules/gke/internals`, `modules/gke/helm`)**: Terraform provisions **empty secret containers** and resource-level `secretAccessor` bindings only — never `google_secret_manager_secret_version` or `kubernetes_secret_v1` populated from `data.google_secret_manager_secret_version`. Secret payloads are populated out-of-band (GCP Console / CLI), and pinned **External Secrets Operator (`2.14.0`, `external-secrets.io/v1`)** authenticates via GKE Workload Identity (`argocd-external-secrets` → `argocd-secrets-sa`) to reconcile native `argocd-repo-creds` and `argocd-oauth-secret` Kubernetes Secrets at runtime.
  - **Load Balancer TLS (`modules/load_balancer`)**: Uses `google_compute_managed_ssl_certificate` with a deterministic domain-hashed name (`<prefix>-cert-<sha256-8>`) and `create_before_destroy = true`, paired with `google_compute_ssl_policy` (`min_tls_version = "TLS_1_2"`, `profile = "MODERN"`/`"RESTRICTED"`) attached to `google_compute_target_https_proxy` — zero TLS private keys in Terraform state, zero legacy TLS 1.0/1.1 negotiation, and zero GCP `409 alreadyExists` deadlocks on domain changes.
  - **Memorystore Redis (`modules/cloud_redis`)**: Defaults `auth_enabled = true` alongside `SERVER_AUTHENTICATION` TLS for defense-in-depth inside the VPC, and provisions only an empty GSM container (no `google_secret_manager_secret_version` duplication). Note that GCP's `google_redis_instance` resource writes `auth_string` into this layer's isolated remote state (`terraform/state/deploy/redis`), which is protected by GCS UBLA, least-privilege IAM, CMEK, and zero binary `tfplan` uploads.
- **Zero Binary `tfplan` CI Artifacts**: Binary `tfplan` files serialize short-lived provider OAuth2 access tokens and sensitive resource attributes. `deploy/runner.sh plan` writes only a human-readable `raw_plan.log`, GitHub Actions uploads only `raw_plan.log` (`retention-days: 1`), and `deploy/runner.sh apply` creates an ephemeral per-layer plan right before apply and immediately deletes it afterwards.
- **Template Sanitization & Downstream CI Handoff**: Only `*.tfvars.example` files are committed in this template repository; `scripts/check_leaks.sh` blocks committed `*.tfvars` by default. Downstream projects can either inject `TF_COMMON_TFVARS` / `TF_COMMON_TFVARS_SECRET` (plus optional `TF_LAYER_TFVARS_B64` and `GCP_BILLING_ACCOUNT_ID`) via GitHub Environments without committing `*.tfvars`, or opt into committed non-secret `*.tfvars` in a private fork with `ALLOW_COMMITTED_TFVARS=true` while retaining all secret/key/state/billing-ID leak checks. Same-repo pull requests automatically run `terraform plan` (fork PRs are excluded from OIDC credentials).

---

## 5. Least-Privilege Workload Identity, GKE & GitOps Guardrails

- **No Default Compute Engine SA Fallback**: Both `modules/compute_vm` and `modules/gke/cluster` require an explicit dedicated Service Account email (`vm-workload-sa` / `gke-node-sa` from `05-iam`), reject empty values or `*-compute@developer.gserviceaccount.com` via Terraform variable validation, and default to narrow least-privilege OAuth scopes instead of `cloud-platform`.
- **Kubernetes RBAC, Kyverno & NetworkPolicy Hardening**:
  - `cluster-infra-mgmt` restricts `devops-cluster-role` to strictly read-only verbs (`get`, `list`, `watch`, excluding `secrets` and `pods/exec`) and scopes app `NetworkPolicy` ingress/egress explicitly (matching `default-ingress-nginx` in `ingressNamespace`, DNS to `kube-system` only, OTel `4317`/`4318`, internal DB/Redis/RMQ, HTTPS `443` excluding `169.254.0.0/16`, and GKE Workload Identity metadata `169.254.169.254/32`).
  - `kyverno-policies` defaults to `Audit` (`kyverno_mode = "Audit"` / `"Enforce"`), excludes GKE/platform system namespaces, enforces non-root across `containers`/`initContainers`/`ephemeralContainers` with `anyPattern`, disallows `:latest` tags while permitting `@sha256:` digests, and requires resource limits.
  - `default-ingress-nginx` runs pinned unprivileged `nginxinc/nginx-unprivileged:1.27-alpine` on port `8080` with Restricted Pod Security Standards (`runAsNonRoot`, dropped `ALL` capabilities, `RuntimeDefault` seccomp).
- **Multi-Zone NEG Annotations**: On multi-zonal GKE clusters, services exposed to the Global HTTPS Load Balancer MUST include `"zones": [...]` in `cloud.google.com/neg` so NEGs exist in every node zone referenced by backend services.
- **Read-Only `kubectl` Convention**: Treat `kubectl` as read-only for inspection (`get`, `describe`, `logs`) and manage cluster changes declaratively via Terraform and ArgoCD GitOps.

---

## 6. FinOps & Compliance Cost Guardrails

- **Scoped SOC2 Audit Logs (`modules/soc2_compliance`)**: Defaults to 6 high-value data-plane services (`storage`, `cloudsql`, `secretmanager`, `kms`, `iam`, `container`) instead of unbounded `allServices`, supports toggling `DATA_READ` independently (`enable_data_read_audit_logs`), and exposes per-log-type `exempted_members` for noisy telemetry/system SAs.
- **FinOps-Tuned VPC Flow Logs (`modules/vpc`)**: Defaults to `INTERVAL_5_MIN` and `0.1` (10%) sampling with optional `filter_expr` pre-ingestion filtering (vs. `INTERVAL_5_SEC` / `0.5`), allows per-layer override via `enable_flow_logs`, and keeps `sandbox_vpc` Flow Logs opt-in.
- **Cold GCS Audit Archival (`modules/logging`)**: Optional `enable_audit_archive_sink = true` routes `cloudaudit.googleapis.com` logs directly to a retention-locked `ARCHIVE` GCS bucket (365-day default) with optional `_Default` Data Access exclusion to avoid \$0.50/GiB Cloud Logging ingestion fees.
- **Actionable Billing Budgets (`deploy/15-budget`, `modules/budget`)**: Combines `CURRENT_SPEND` (`[0.5, 0.8, 0.9, 1.0]`) and `FORECASTED_SPEND` (`[0.8, 1.0]`) thresholds, routes alerts via `all_updates_rule` (auto-wiring Cloud Monitoring email/Slack channels from `14-monitoring`, optional Pub/Sub topic, and `enable_project_level_recipients = true`), and automatically enables a \$50/mo Cloud Logging cap (`services/5490-F7B7-8DF6`) when `enable_soc2_compliance = true`.

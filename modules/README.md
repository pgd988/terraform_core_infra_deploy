# `./modules` — Reusable Terraform Module Library

This directory contains **stateless, reusable Terraform building blocks** consumed by `./bootstrap/` and `./deploy/<NN-layer>/`.

- **Do not run `terraform apply` inside `./modules/`.** Modules declare no `backend` or `provider` configuration blocks — providers and remote states are owned by the calling layer in `./deploy/` or `./bootstrap/`.
- **Offline unit tests live alongside modules** in `modules/<name>/tests/*.tftest.hcl` and run with mocked providers via `./scripts/run_tests.sh` (no GCP credentials required).

---

## Module Catalog

| Module Path | Consumed By | Purpose |
| :--- | :--- | :--- |
| [github_identity/](./github_identity/) | `bootstrap/` | GitHub Actions OIDC Workload Identity Pool & Provider with CEL `repository_owner` / `repository_owner_id` guards |
| [project_services/](./project_services/) | `deploy/00-project-services/` | Centralized GCP API enablement (`disable_on_destroy = false`) |
| [vpc/](./vpc/) | `deploy/01-network/` | Multi-subnet VPC, FinOps-tuned VPC Flow Logs (`INTERVAL_5_MIN`, `0.1` sampling, `filter_expr`), Cloud NAT, Private Services Access peering |
| [firewall/](./firewall/) | `deploy/01-network/` | IAP-only SSH (`35.235.240.0/20`), all 4 GCP LB health-check ranges, internal/DB rules, custom rules |
| [soc2_compliance/](./soc2_compliance/) | `deploy/02-security/` | Scoped project & organization Cloud Audit Logging (6 high-value default services or `allServices`, `DATA_READ` toggle, per-log-type `exempted_members`) |
| [kms/](./kms/) | `deploy/02-security/` | 90-day rotating CMEK keyring/key + IAM bindings for Compute, GKE, Artifact Registry, and Cloud SQL agents |
| [secret_manager/](./secret_manager/) | `deploy/02-security/` | Empty Secret Manager containers, CMEK, `version_destroy_ttl`, `secretAccessor` bindings, regex ID validation |
| [vpc_service_controls/](./vpc_service_controls/) | `deploy/02-security/` | Project-bound VPC-SC Service Perimeter, IP Access Levels, and IAM Ingress Policies |
| [org_policies/](./org_policies/) | *(Standalone org root)* | Organization/folder/project boolean & list org policies + Access Context Manager Access Policy |
| [artifact_registry/](./artifact_registry/) | `deploy/03-artifact-registry/` | Docker registry with vulnerability scanning, immutable tags, CMEK, and version cleanup policies |
| [logging/](./logging/) | `deploy/04-logging/` | Hardened `_Default` Cloud Logging bucket retention, cost-saving exclusions, and optional cold GCS audit-log archive sink (365-day `ARCHIVE` + retention policy) |
| [iam/](./iam/) | `deploy/05-iam/` | Declarative Service Accounts, additive project IAM roles, GKE Workload Identity bindings, custom role template |
| [cloud_sql_postgresql/](./cloud_sql_postgresql/) | `deploy/06-cloud-sql/` | Private-IP PostgreSQL, HA, read replica, backups/PITR, CMEK, toggleable **Query Insights** (`enable_query_insights`), passwordless IAM group & SA database users |
| [cloud_redis/](./cloud_redis/) | `deploy/07-redis/` | Managed Memorystore Redis with AUTH (`auth_enabled = true` default) + TLS (`SERVER_AUTHENTICATION`) and empty GSM container (no `secret_version` duplication) |
| [compute_vm/](./compute_vm/) | `deploy/08-vms/` | Hardened GCE VMs (`deletion_protection`, OS Login, CMEK, Confidential Compute, mandatory least-privilege SA blocking Default Compute SA, minimal OAuth scopes, unmanaged IG, disk snapshots) |
| [gke/cluster/](./gke/cluster/) | `deploy/09-gke/` | GKE cluster (Dataplane V2 + Hubble, mandatory least-privilege node SA blocking Default Compute SA, minimal node OAuth scopes, Workload Identity, Secret Manager CSI, DNS CP, Cost Allocation, multi-zone pools) |
| [gke/internals/](./gke/internals/) | `deploy/10-gke-addons/` | `kubernetes_*_v1` namespaces/services, multi-zone standalone NEG annotations, empty GSM secret containers + Workload Identity binding (`argocd-external-secrets` → `argocd-secrets-sa`) |
| [gke/helm/](./gke/helm/) | `deploy/10-gke-addons/` | Helm releases for **default-ingress-nginx** (non-root Restricted-PSS, port-8080 `default.conf` + `/healthz`), **cluster-infra-mgmt** (read-only RBAC & scoped NetPol), pinned **External Secrets Operator** (`2.14.0`) + **ArgoCD** (`7.9.1`, `SecretStore` + `ExternalSecret` sync, Dex OIDC & CI account), pinned **Argo Rollouts** (`2.43.12`), and pinned **OpenTelemetry Collector** (`0.93.1`, `gke/helm/otel-collector/`) |
| [gke/kyverno/](./gke/kyverno/) | `deploy/10-gke-addons/` | Pinned Kyverno (`3.9.2`) policy engine + Pod Security Standards & image-hygiene policies (`gke/helm/helm/kyverno-policies/`, `Audit` default / `Enforce` opt-in with system exclusions) |
| [load_balancer/](./load_balancer/) | `deploy/11-load-balancer/` | Global Classic HTTPS Load Balancer with domain-hashed Google-managed SSL certificate (zero TLS private keys in state, deadlock-free domain updates), `google_compute_ssl_policy` (`min_tls_version = "TLS_1_2"`, `MODERN`/`RESTRICTED`), `USE_SERVING_PORT` health check, multi-zone NEG & host routing |
| [firebase/](./firebase/) | `deploy/12-firebase/` | Generic Firebase project, template Android/Apple apps, App Check, Test Lab bucket, default-deny `rules/firestore.rules` |
| [cloud_storage/](./cloud_storage/) | `deploy/13-storage/` | Hardened GCS buckets (UBLA, enforced PAP, versioning, 7-day soft delete, CMEK, lifecycle, CORS, additive IAM) |
| [monitoring/](./monitoring/) | `deploy/14-monitoring/` | Email/Slack notification channels + templates for alerts, SLOs, custom metrics, and dashboards |
| [budget/](./budget/) | `deploy/15-budget/` | Project-wide and service-scoped GCP billing budgets with dual `CURRENT_SPEND` + `FORECASTED_SPEND` thresholds and `all_updates_rule` routing (Monitoring channels, Pub/Sub, project-level recipients) |

---

## How to Extend or Reuse a Module in `./deploy/`

To call a module inside any `./deploy/<NN-layer>/main.tf`, reference it by relative path (`../../modules/<module>`):

```hcl
module "custom_bucket" {
  source = "../../modules/cloud_storage"

  project_id = var.project_id
  name       = "${var.project_id}-custom-archive"
  location   = var.region
  labels     = local.common_labels
}
```

## Running Module Unit Tests

```bash
# Run all module & bootstrap tests offline (requires Terraform >= 1.7.0)
sh ./scripts/run_tests.sh

# Or test a single module directly
cd modules/gke/cluster
terraform init -backend=false
terraform test
```

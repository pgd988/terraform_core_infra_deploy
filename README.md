# GCP Core Infrastructure Deployment (Multi-State Terraform Template)

A modular, multi-state, feature-flag-driven Terraform template for deploying production-ready Google Cloud Platform (GCP) infrastructure with **keyless GitHub Actions CI/CD** (OIDC Workload Identity Federation) and strict **data-leak prevention** guardrails.

> **Template Notice:** This repository contains **zero real project data, credentials, domains, or IDs**. All committed variable files are `*.tfvars.example` templates using RFC 2606 (`example.com`) and generic placeholders.

---

## How `./modules` and `./deploy` Relate

This repository separates **reusable infrastructure definitions** (`./modules`) from **runnable, stateful environment layers** (`./deploy` and `./bootstrap`):

```text
  ./bootstrap/                         Day-0 root (run once locally, then migrate state to GCS)
      └── calls ../modules/github_identity
      └── creates GCS state bucket + GitHub Actions WIF + CI Service Accounts

  ./deploy/common.tfvars               Shared settings (project_id, region, state_bucket, layer toggles)
      │
      ▼  synced by ./deploy/init.sh & ./deploy/runner.sh
  ./deploy/<NN-layer>/                 Runnable Terraform roots (each has its OWN GCS state file)
      ├── backend.tf                   Remote GCS state: terraform/state/deploy/<layer>
      ├── providers.tf                 Bounded providers (~> 6.15, ~> 2.23, ~> 2.11) + committed .terraform.lock.hcl
      ├── terraform.tfvars             Layer-specific config (copied from terraform.tfvars.example)
      ├── main.tf  ──────────────────► calls ../../modules/<module>  (+ reads upstream remote state)
      └── outputs.tf                   Exports IDs consumed by downstream ./deploy/ layers

  ./modules/<module>/                  Stateless reusable library (NEVER run `terraform apply` here)
      ├── main.tf / variables.tf       Defines HOW a GCP or Kubernetes component is provisioned
      ├── outputs.tf / versions.tf     Module contract & provider constraints
      └── tests/*.tftest.hcl           Offline unit tests using mock providers
```

**Key Rules of Thumb:**
1. **Run Terraform only inside `./bootstrap/` or `./deploy/<NN-layer>/`** (never directly inside `./modules/`).
2. **`./modules/` defines capabilities; `./deploy/` decides what gets deployed and how layers connect.** For example, `modules/gke/` contains the reusable GKE cluster, internals, Helm (`default-ingress-nginx`, `argocd`, `argo-rollouts`, `cluster-infra-mgmt`, `otel-collector`), and `kyverno` modules, while `deploy/09-gke/` provisions the cluster control plane & node pools (GCP provider only) and `deploy/10-gke-addons/` deploys the in-cluster workloads by reading cluster credentials from `09-gke` remote state — eliminating Terraform's provider-in-same-state anti-pattern.
3. **Cross-layer wiring happens in `./deploy/` via `terraform_remote_state`** — downstream layers (like `09-gke`, `10-gke-addons`, or `11-load-balancer`) read outputs from upstream states (`01-network`, `02-security`, `05-iam`, `08-vms`, `09-gke`) without coupling everything into one monolithic state file.

For deeper guides inside each directory, see [deploy/README.md](./deploy/README.md) and [modules/README.md](./modules/README.md).

---

## Complete Layer-to-Module Mapping

Layers `00` through `15` are numbered in exact topological dependency order:

| Deploy Layer (`./deploy/`) | Remote State Prefix | Modules Called (`./modules/`) | Consumes Remote State From | Key Features & Toggles |
| :--- | :--- | :--- | :--- | :--- |
| **[bootstrap/](./bootstrap/)** | `terraform/state/bootstrap` | `modules/github_identity` | *(Day-0)* | Hardened GCS state bucket, GitHub Actions OIDC WIF, `terraform-admin`, `github-actions-tf`, `github-ar-builder`, optional `github-firebase-deploy` |
| **[00-project-services](./deploy/00-project-services/)** | `.../deploy/project-services` | `modules/project_services` | — | Centralized GCP API enablement (`disable_on_destroy = false`) |
| **[01-network](./deploy/01-network/)** | `.../deploy/network` | `modules/vpc`, `modules/firewall` | — | Multi-subnet VPC, Cloud NAT, FinOps-tuned Flow Logs (`INTERVAL_5_MIN`, `0.1` sampling, `filter_expr`), Private Services Access, IAP-only SSH & LB health-check firewalls, optional `sandbox_vpc` |
| **[02-security](./deploy/02-security/)** | `.../deploy/security` | `modules/soc2_compliance`, `modules/kms`, `modules/secret_manager`, `modules/vpc_service_controls` | — | Scoped Cloud Audit Logging (+ `DATA_READ` toggle & `exempted_members`), 90-day rotating CMEK keys, empty Secret Manager containers, optional VPC-SC perimeter |
| **[03-artifact-registry](./deploy/03-artifact-registry/)** | `.../deploy/artifact-registry` | `modules/artifact_registry` | `02-security` *(if SOC2)* | Docker registry, vulnerability scanning, immutable tags, version cleanup policy |
| **[04-logging](./deploy/04-logging/)** | `.../deploy/logging` | `modules/logging` | — | Managed `_Default` log bucket retention, cost-saving exclusions, optional cold GCS audit-log archive sink (365-day `ARCHIVE`) |
| **[05-iam](./deploy/05-iam/)** | `.../deploy/iam` | `modules/iam` | — | Least-privilege Service Accounts (`gke-node-sa`, `vm-workload-sa`, app SAs), GKE Workload Identity bindings, custom role template |
| **[06-cloud-sql](./deploy/06-cloud-sql/)** | `.../deploy/cloud-sql` | `modules/cloud_sql_postgresql` | `01-network`, `02-security` | Private-IP PostgreSQL, HA, read replica, PITR, CMEK, passwordless IAM group & SA auth, toggleable **Query Insights** (`enable_postgres`, `enable_query_insights`) |
| **[07-redis](./deploy/07-redis/)** | `.../deploy/redis` | `modules/cloud_redis` | `01-network` | Managed Memorystore Redis with AUTH (`auth_enabled = true` default) + TLS (`SERVER_AUTHENTICATION`) and empty GSM container (`enable_redis`) |
| **[08-vms](./deploy/08-vms/)** | `.../deploy/vms` | `modules/compute_vm` | `01-network`, `02-security`, `05-iam` | App, DB, RabbitMQ (+ unmanaged IG), Redis, Monitoring VMs with mandatory least-privilege `vm-workload-sa` (blocks Default Compute SA), IAP SSH, OS Login, daily disk snapshots |
| **[09-gke](./deploy/09-gke/)** | `.../deploy/gke` | `modules/gke/cluster` | `01-network`, `02-security`, `05-iam` | GKE cluster & multi-zone node pools (GCP provider only), Dataplane V2, mandatory `gke-node-sa` (blocks Default Compute SA), Secret Manager CSI, DNS CP, Cost Allocation |
| **[10-gke-addons](./deploy/10-gke-addons/)** | `.../deploy/gke-addons` | `modules/gke/internals`, `modules/gke/helm` *(+ `otel-collector`)*, `modules/gke/kyverno` | `09-gke` | In-cluster workloads isolated from cluster state: **Non-root NGINX Ingress**, **Pinned External Secrets Operator + ArgoCD + Rollouts** (zero-state-secret GSM sync), **Read-Only RBAC & Scoped NetPol**, **Pinned OpenTelemetry Collector**, **Pinned Kyverno** |
| **[11-load-balancer](./deploy/11-load-balancer/)** | `.../deploy/load-balancer` | `modules/load_balancer` | `08-vms` *(if RMQ)* | Global Classic HTTPS LB with domain-hashed Google-managed SSL certificate (zero private keys in state, deadlock-free domain updates), TLS 1.2+ SSL policy (`google_compute_ssl_policy`), multi-zone GKE NEG backends (NGINX, ArgoCD), RabbitMQ UI routing (`enable_lb`) |
| **[12-firebase](./deploy/12-firebase/)** | `.../deploy/firebase` | `modules/firebase` | — | Generic Firebase project, template Android/Apple apps, App Check, Test Lab bucket, default-deny `firestore.rules` |
| **[13-storage](./deploy/13-storage/)** | `.../deploy/storage` | `modules/cloud_storage` | `02-security` *(if SOC2)* | Hardened GCS buckets (UBLA, enforced PAP, versioning, 7-day soft delete, lifecycle, additive IAM) |
| **[14-monitoring](./deploy/14-monitoring/)** | `.../deploy/monitoring` | `modules/monitoring` | — | Email/Slack notification channels + alert, SLO, metric, and dashboard templates |
| **[15-budget](./deploy/15-budget/)** | `.../deploy/budget` | `modules/budget` | `14-monitoring` *(optional)* | Project-wide & service-scoped billing budgets (`CURRENT_SPEND` + `FORECASTED_SPEND`, `all_updates_rule` Monitoring/PubSub routing, SOC2 Cloud Logging cap) |

*(An additional standalone org-level module, [modules/org_policies](./modules/org_policies/), is included for organizations managing Org Policies and Access Context Manager policies in a separate org-scoped state.)*

---

## Inside `deploy/09-gke/` & `deploy/10-gke-addons/` (Cluster vs. In-Cluster Add-Ons)

Cluster infrastructure (`deploy/09-gke/`, GCP provider only) is cleanly separated from in-cluster Kubernetes/Helm workloads (`deploy/10-gke-addons/`, reading cluster credentials from `09-gke` remote state). Feature flags live in [deploy/09-gke/terraform.tfvars.example](./deploy/09-gke/terraform.tfvars.example) and [deploy/10-gke-addons/terraform.tfvars.example](./deploy/10-gke-addons/terraform.tfvars.example):

| Feature | Layer & Toggle | Module & Chart Path |
| :--- | :--- | :--- |
| **GKE Cluster & Node Pools** | `09-gke`: `enable_gke = true` | `modules/gke/cluster/` |
| **Namespaces, Multi-Zone NEGs & GSM Secret Containers + WIF SA** | `10-gke-addons`: `enable_gke_addons = true`, `enable_gke_internals = true` | `modules/gke/internals/` |
| **Default NGINX Ingress** *(non-root Restricted-PSS)* | `10-gke-addons`: `enable_helm = true` | `modules/gke/helm/` → `modules/gke/helm/helm/default-ingress-nginx/` |
| **Cluster RBAC & Scoped Network Policies** | `10-gke-addons`: `enable_helm = true` | `modules/gke/helm/` → `modules/gke/helm/helm/cluster-infra-mgmt/` |
| **ArgoCD (`7.9.1`), Argo Rollouts (`2.43.12`) & ESO (`2.14.0`)** *(+ GSM Workload Identity sync, Dex SSO & CI account)* | `10-gke-addons`: `enable_helm = true`, `enable_argocd = true` | `modules/gke/helm/` → `modules/gke/helm/helm/argocd/` |
| **OpenTelemetry Collector (`0.93.1`)** *(Cloud Trace tail sampling)* | `10-gke-addons`: `enable_helm = true`, `enable_otel_collector = true` | `modules/gke/helm/otel-collector/` |
| **Kyverno (`3.9.2`) & PSS Policies** | `10-gke-addons`: `enable_kyverno = true` (`kyverno_mode = "Audit"`) | `modules/gke/kyverno/` → `modules/gke/helm/helm/kyverno-policies/` |

---

## Step-by-Step Usage

### Prerequisites
- Terraform `>= 1.7.0` (required for `terraform test` mock providers; `1.11.4` used in GitHub Actions)
- Google Cloud SDK (`gcloud`) authenticated with permissions to bootstrap the project
- Python 3 (used by `deploy/init.sh` to synchronize shared variables)

### Step 0: Day-0 Bootstrap (Remote State + GitHub WIF)

```bash
cd bootstrap
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your project_id, bucket_name, github_owner, and github_infra_repo
terraform init -lockfile=readonly
terraform apply
```

Configure the resulting outputs as **GitHub Repository / Environment Variables** (if configured at the Environment level rather than Repository level, also set repository variable `ENABLE_TERRAFORM_CI=true`):
- `GCP_WIF_PROVIDER`
- `GITHUB_ACTIONS_WIF_SA`
- `TERRAFORM_ADMIN_SA`
- `TF_STATE_BUCKET`
- **Downstream config handoff** *(choose one)*:
  - **Path A (Recommended — zero committed `*.tfvars`)**: Set `TF_COMMON_TFVARS` (or secret `TF_COMMON_TFVARS_SECRET`) in your `plan` & `apply` GitHub Environments (plus optional secret `GCP_BILLING_ACCOUNT_ID`). Same-repo PRs automatically run `plan` and post a summary.
  - **Path B (Private downstream GitOps repo)**: Commit non-secret `deploy/common.tfvars` / layer `terraform.tfvars` and set repository variable `ALLOW_COMMITTED_TFVARS=true` (keep secrets/billing IDs out of Git via `GCP_BILLING_ACCOUNT_ID`).

Uncomment `backend "gcs"` in [bootstrap/backend.tf](./bootstrap/backend.tf) and migrate bootstrap state to GCS:

```bash
terraform init -lockfile=readonly -migrate-state -backend-config="bucket=YOUR_STATE_BUCKET_NAME"
```

### Step 1: Configure Shared Settings & Initialize `./deploy/`

```bash
cd deploy
cp common.tfvars.example common.tfvars
# Edit common.tfvars with your project_id, region, zone, state_bucket, main_domain,
# and set enable_<layer> = true for the layers you want to deploy.

# Copy every layer's terraform.tfvars.example -> terraform.tfvars (gitignored),
# sync shared values from common.tfvars, and run `terraform init -lockfile=readonly` on all layers:
./init.sh --bootstrap-examples
```

### Step 2: Customize Layer Configs & Deploy

**Option A — Run all enabled layers in topological order:**
```bash
cd deploy
# Edit any layer-specific terraform.tfvars (for example, enable_argocd / enable_kyverno /
# enable_otel_collector inside deploy/10-gke-addons/terraform.tfvars)
./runner.sh plan
./runner.sh apply
```

**Option B — Work on a single layer independently:**
```bash
cd deploy/09-gke
../init.sh --sync-only   # Refresh shared vars from deploy/common.tfvars
../init.sh               # Initialize this layer's GCS backend only
terraform plan
terraform apply
```

---

## Local Verification, Supply-Chain & Data-Leak Checks

Run formatting, leak checks, Trivy secret + IaC misconfiguration scans, TFLint, and offline unit tests (zero GCP credentials required):

```bash
terraform fmt -check -recursive bootstrap deploy modules
bash ./scripts/check_leaks.sh
trivy fs --scanners secret --exit-code 1 .
trivy config --severity HIGH,CRITICAL --exit-code 1 .
tflint --init --config="$(pwd)/.tflint.hcl" && tflint --recursive --config="$(pwd)/.tflint.hcl"
sh ./scripts/run_tests.sh
```

See [docs/CONCEPTS.md](./docs/CONCEPTS.md), [deploy/README.md](./deploy/README.md), and [modules/README.md](./modules/README.md) for detailed reference documentation.

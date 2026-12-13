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
      ├── providers.tf                 GCP / Kubernetes / Helm / TLS providers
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
2. **`./modules/` defines capabilities; `./deploy/` decides what gets deployed and how layers connect.** For example, `modules/gke/` contains the reusable GKE cluster, internals, Helm (`default-ingress-nginx`, `argocd`, `argo-rollouts`, `cluster-infra-mgmt`, `otel-collector`), and `kyverno` modules, while `deploy/09-gke/` instantiates them together, passes your VPC/IAM/KMS remote-state outputs, and controls each add-on via feature flags in `deploy/09-gke/terraform.tfvars`.
3. **Cross-layer wiring happens in `./deploy/` via `terraform_remote_state`** — downstream layers (like `09-gke` or `10-load-balancer`) read outputs from upstream states (`01-network`, `02-security`, `05-iam`, `08-vms`) without coupling everything into one monolithic state file.

For deeper guides inside each directory, see [deploy/README.md](./deploy/README.md) and [modules/README.md](./modules/README.md).

---

## Complete Layer-to-Module Mapping

Layers `00` through `14` are numbered in exact topological dependency order:

| Deploy Layer (`./deploy/`) | Remote State Prefix | Modules Called (`./modules/`) | Consumes Remote State From | Key Features & Toggles |
| :--- | :--- | :--- | :--- | :--- |
| **[bootstrap/](./bootstrap/)** | `terraform/state/bootstrap` | `modules/github_identity` | *(Day-0)* | Hardened GCS state bucket, GitHub Actions OIDC WIF, `terraform-admin`, `github-actions-tf`, `github-ar-builder`, optional `github-firebase-deploy` |
| **[00-project-services](./deploy/00-project-services/)** | `.../deploy/project-services` | `modules/project_services` | — | Centralized GCP API enablement (`disable_on_destroy = false`) |
| **[01-network](./deploy/01-network/)** | `.../deploy/network` | `modules/vpc`, `modules/firewall` | — | Multi-subnet VPC, Cloud NAT, flow logs, Private Services Access, IAP-only SSH & LB health-check firewalls, optional `sandbox_vpc` |
| **[02-security](./deploy/02-security/)** | `.../deploy/security` | `modules/soc2_compliance`, `modules/kms`, `modules/secret_manager`, `modules/vpc_service_controls` | — | Cloud Audit Logging, 90-day rotating CMEK keys, empty Secret Manager containers, optional VPC-SC perimeter |
| **[03-artifact-registry](./deploy/03-artifact-registry/)** | `.../deploy/artifact-registry` | `modules/artifact_registry` | `02-security` *(if SOC2)* | Docker registry, vulnerability scanning, immutable tags, version cleanup policy |
| **[04-logging](./deploy/04-logging/)** | `.../deploy/logging` | `modules/logging` | — | Managed `_Default` log bucket retention + cost-saving exclusions |
| **[05-iam](./deploy/05-iam/)** | `.../deploy/iam` | `modules/iam` | — | Least-privilege Service Accounts (`gke-node-sa`, app SAs), GKE Workload Identity bindings, custom role template |
| **[06-cloud-sql](./deploy/06-cloud-sql/)** | `.../deploy/cloud-sql` | `modules/cloud_sql_postgresql` | `01-network`, `02-security` | Private-IP PostgreSQL, HA, read replica, PITR, CMEK, passwordless IAM group & SA auth (`enable_postgres`) |
| **[07-redis](./deploy/07-redis/)** | `.../deploy/redis` | `modules/cloud_redis` | `01-network` | Managed Memorystore Redis with TLS (`SERVER_AUTHENTICATION`) & AUTH (`enable_redis`) |
| **[08-vms](./deploy/08-vms/)** | `.../deploy/vms` | `modules/compute_vm` | `01-network`, `02-security` | App, DB, RabbitMQ (+ unmanaged IG), Redis, Monitoring VMs, IAP SSH, OS Login, daily disk snapshot schedules |
| **[09-gke](./deploy/09-gke/)** | `.../deploy/gke` | `modules/gke/cluster`, `modules/gke/internals`, `modules/gke/helm` *(+ `otel-collector`)*, `modules/gke/kyverno` | `01-network`, `02-security`, `05-iam` | GKE Dataplane V2, Secret Manager CSI, DNS CP, Cost Allocation, **Default NGINX Ingress**, **ArgoCD + Rollouts**, **Cluster RBAC/NetPol**, **OpenTelemetry Collector**, **Kyverno** |
| **[10-load-balancer](./deploy/10-load-balancer/)** | `.../deploy/load-balancer` | `modules/load_balancer` | `08-vms` *(if RMQ)* | Global Classic HTTPS LB, multi-zone GKE NEG backends (NGINX, ArgoCD), RabbitMQ UI routing (`enable_lb`) |
| **[11-firebase](./deploy/11-firebase/)** | `.../deploy/firebase` | `modules/firebase` | — | Generic Firebase project, template Android/Apple apps, App Check, Test Lab bucket, default-deny `firestore.rules` |
| **[12-storage](./deploy/12-storage/)** | `.../deploy/storage` | `modules/cloud_storage` | `02-security` *(if SOC2)* | Hardened GCS buckets (UBLA, enforced PAP, versioning, 7-day soft delete, lifecycle, additive IAM) |
| **[13-budget](./deploy/13-budget/)** | `.../deploy/budget` | `modules/budget` | — | Project-wide & service-scoped billing budgets with forecasted spend alerts |
| **[14-monitoring](./deploy/14-monitoring/)** | `.../deploy/monitoring` | `modules/monitoring` | — | Email/Slack notification channels + alert, SLO, metric, and dashboard templates |

*(An additional standalone org-level module, [modules/org_policies](./modules/org_policies/), is included for organizations managing Org Policies and Access Context Manager policies in a separate org-scoped state.)*

---

## Inside `deploy/09-gke/` (GKE Add-Ons & Local Helm Charts)

All Kubernetes platform add-ons are controlled through feature flags in [deploy/09-gke/terraform.tfvars.example](./deploy/09-gke/terraform.tfvars.example) and backed by submodules under [modules/gke/](./modules/gke/):

| Feature | Toggle in `deploy/09-gke/terraform.tfvars` | Module & Chart Path |
| :--- | :--- | :--- |
| **GKE Cluster & Node Pools** | `enable_gke = true` | `modules/gke/cluster/` |
| **Namespaces, Multi-Zone NEGs & GSM Secrets** | `enable_gke_internals = true` | `modules/gke/internals/` |
| **Default NGINX Ingress** | `enable_helm = true` | `modules/gke/helm/` → `modules/gke/helm/helm/default-ingress-nginx/` |
| **Cluster RBAC & Network Policies** | `enable_helm = true` | `modules/gke/helm/` → `modules/gke/helm/helm/cluster-infra-mgmt/` |
| **ArgoCD & Argo Rollouts** *(+ Dex SSO & CI account)* | `enable_helm = true`, `enable_argocd = true` | `modules/gke/helm/` → `modules/gke/helm/helm/argocd/` |
| **OpenTelemetry Collector** *(Cloud Trace tail sampling)* | `enable_helm = true`, `enable_otel_collector = true` | `modules/gke/helm/otel-collector/` |
| **Kyverno Policy Engine & PSS Policies** | `enable_kyverno = true` (`kyverno_mode = "audit"`) | `modules/gke/kyverno/` → `modules/gke/helm/helm/kyverno-policies/` |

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
terraform init
terraform apply
```

Configure the resulting outputs as **GitHub Repository / Environment Variables**:
- `GCP_WIF_PROVIDER`
- `GITHUB_ACTIONS_WIF_SA`
- `TERRAFORM_ADMIN_SA`
- `TF_STATE_BUCKET`

Uncomment `backend "gcs"` in [bootstrap/backend.tf](./bootstrap/backend.tf) and migrate bootstrap state to GCS:

```bash
terraform init -migrate-state -backend-config="bucket=YOUR_STATE_BUCKET_NAME"
```

### Step 1: Configure Shared Settings & Initialize `./deploy/`

```bash
cd deploy
cp common.tfvars.example common.tfvars
# Edit common.tfvars with your project_id, region, zone, state_bucket, main_domain,
# and set enable_<layer> = true for the layers you want to deploy.

# Copy every layer's terraform.tfvars.example -> terraform.tfvars (gitignored),
# sync shared values from common.tfvars, and run `terraform init` on all layers:
./init.sh --bootstrap-examples
```

### Step 2: Customize Layer Configs & Deploy

**Option A — Run all enabled layers in topological order:**
```bash
cd deploy
# Edit any layer-specific terraform.tfvars (for example, enable_argocd / enable_kyverno /
# enable_otel_collector inside deploy/09-gke/terraform.tfvars)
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

## Local Verification & Data-Leak Checks

Run formatting, leak checks, and offline unit tests (zero GCP credentials required):

```bash
terraform fmt -check -recursive bootstrap deploy modules
bash ./scripts/check_leaks.sh
sh ./scripts/run_tests.sh
```

See [docs/CONCEPTS.md](./docs/CONCEPTS.md), [deploy/README.md](./deploy/README.md), and [modules/README.md](./modules/README.md) for detailed reference documentation.

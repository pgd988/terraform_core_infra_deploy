terraform {
  required_version = ">= 1.7.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.15"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.11"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

data "google_client_config" "default" {}

# Read cluster endpoint & CA certificate from the already-applied 09-gke remote state
# (avoids the Terraform provider-in-same-state anti-pattern on greenfield applies).
data "terraform_remote_state" "gke" {
  backend = "gcs"
  config = {
    bucket = var.state_bucket
    prefix = "terraform/state/deploy/gke"
  }
}

locals {
  gke_endpoint       = try(data.terraform_remote_state.gke.outputs.gke_cluster_endpoint, null)
  gke_ca_certificate = try(data.terraform_remote_state.gke.outputs.gke_cluster_ca_certificate, null)
}

provider "kubernetes" {
  host                   = local.gke_endpoint != null && local.gke_endpoint != "" ? "https://${local.gke_endpoint}" : "http://localhost"
  token                  = data.google_client_config.default.access_token
  cluster_ca_certificate = local.gke_ca_certificate != null && local.gke_ca_certificate != "" ? base64decode(local.gke_ca_certificate) : ""
}

provider "helm" {
  kubernetes {
    host                   = local.gke_endpoint != null && local.gke_endpoint != "" ? "https://${local.gke_endpoint}" : "http://localhost"
    token                  = data.google_client_config.default.access_token
    cluster_ca_certificate = local.gke_ca_certificate != null && local.gke_ca_certificate != "" ? base64decode(local.gke_ca_certificate) : ""
  }
}

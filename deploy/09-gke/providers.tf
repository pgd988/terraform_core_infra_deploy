terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.15.0"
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

provider "kubernetes" {
  host                   = try("https://${module.gke_cluster.endpoint}", "http://localhost")
  token                  = data.google_client_config.default.access_token
  cluster_ca_certificate = try(base64decode(module.gke_cluster.cluster_ca_certificate), "")
}

provider "helm" {
  kubernetes {
    host                   = try("https://${module.gke_cluster.endpoint}", "http://localhost")
    token                  = data.google_client_config.default.access_token
    cluster_ca_certificate = try(base64decode(module.gke_cluster.cluster_ca_certificate), "")
  }
}

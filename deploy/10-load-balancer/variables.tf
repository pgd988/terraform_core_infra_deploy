variable "project_id" {
  type = string
}

variable "region" {
  type    = string
  default = "europe-west1"
}

variable "zone" {
  type    = string
  default = "europe-west1-b"
}

variable "neg_zones" {
  description = "Zones for multi-zone standalone GKE NEGs (defaults to 09-gke node_locations if empty)."
  type        = list(string)
  default     = ["europe-west1-b", "europe-west1-c", "europe-west1-d"]
}

variable "state_bucket" {
  type = string
}

variable "main_domain" {
  type    = string
  default = "example.com"
}

variable "lb_name" {
  type    = string
  default = "app-url-map"
}

variable "enable_lb" {
  type    = bool
  default = false
}

variable "enable_helm" {
  type    = bool
  default = true
}

variable "enable_argocd" {
  type    = bool
  default = false
}

variable "argocd_domain" {
  type    = string
  default = "acd.example.com"
}

variable "lb_cert_trigger" {
  type    = string
  default = "1"
}

variable "enable_rmq_vm" {
  type    = bool
  default = false
}

variable "rmq_admin_domain" {
  type    = string
  default = "rmq.example.com"
}

variable "rmq_admin_port" {
  type    = number
  default = 15672
}

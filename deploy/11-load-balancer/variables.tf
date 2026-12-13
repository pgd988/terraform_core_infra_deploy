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
  description = "Zones for multi-zone standalone GKE NEGs."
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

variable "additional_ssl_domains" {
  description = "Optional additional hostnames covered by the Google-managed SSL certificate."
  type        = list(string)
  default     = []
}

variable "ssl_policy_profile" {
  description = "GCP SSL policy cipher profile: MODERN (default), RESTRICTED, or FIPS_202205."
  type        = string
  default     = "MODERN"
}

variable "ssl_policy_min_tls_version" {
  description = "Minimum TLS protocol version enforced on the HTTPS Load Balancer: TLS_1_2 (default) or TLS_1_3."
  type        = string
  default     = "TLS_1_2"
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

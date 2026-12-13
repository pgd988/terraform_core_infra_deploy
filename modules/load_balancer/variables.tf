variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "create_lb" {
  description = "Whether to create the Global Classic HTTPS Load Balancer."
  type        = bool
  default     = true
}

variable "lb_name" {
  description = "Name for the Load Balancer URL Map and Google-managed SSL certificate prefix."
  type        = string
  default     = "app-url-map"
}

variable "main_domain" {
  description = "Primary domain covered by the Google-managed SSL certificate."
  type        = string
  default     = "example.com"
}

variable "additional_ssl_domains" {
  description = "Optional extra hostnames to include in the Google-managed SSL certificate."
  type        = list(string)
  default     = []
}

variable "ssl_policy_profile" {
  description = "GCP SSL policy cipher profile: MODERN (default), RESTRICTED, or FIPS_202205."
  type        = string
  default     = "MODERN"

  validation {
    condition     = contains(["MODERN", "RESTRICTED", "FIPS_202205"], var.ssl_policy_profile)
    error_message = "ssl_policy_profile must be MODERN, RESTRICTED, or FIPS_202205 (legacy COMPATIBLE is disallowed)."
  }
}

variable "ssl_policy_min_tls_version" {
  description = "Minimum TLS protocol version enforced by the Load Balancer SSL policy: TLS_1_2 (default) or TLS_1_3 (requires RESTRICTED profile)."
  type        = string
  default     = "TLS_1_2"

  validation {
    condition     = contains(["TLS_1_2", "TLS_1_3"], var.ssl_policy_min_tls_version)
    error_message = "ssl_policy_min_tls_version must be TLS_1_2 or TLS_1_3 (TLS_1_0 and TLS_1_1 are disallowed)."
  }
}

variable "zone" {
  description = "Fallback GCP zone when neg_zones is empty."
  type        = string
}

variable "neg_zones" {
  description = "List of GCP zones for multi-zone standalone GKE Network Endpoint Groups."
  type        = list(string)
  default     = []
}

variable "enable_helm" {
  description = "Whether NGINX Ingress NEG backend is enabled."
  type        = bool
  default     = true
}

variable "enable_argocd" {
  description = "Whether ArgoCD NEG backend and host routing are enabled."
  type        = bool
  default     = false
}

variable "argocd_domain" {
  description = "Hostname routed to ArgoCD."
  type        = string
  default     = "acd.example.com"
}

variable "enable_rmq_vm" {
  description = "Whether RabbitMQ Admin UI backend and host routing are enabled."
  type        = bool
  default     = false
}

variable "rmq_instance_group" {
  description = "Self-link/ID of the RabbitMQ unmanaged instance group."
  type        = string
  default     = null
}

variable "rmq_admin_domain" {
  description = "Hostname routed to the RabbitMQ Admin UI."
  type        = string
  default     = "rmq.example.com"
}

variable "rmq_admin_port" {
  description = "TCP port for the RabbitMQ Admin UI."
  type        = number
  default     = 15672
}

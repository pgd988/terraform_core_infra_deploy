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
  description = "Name for the Load Balancer URL Map."
  type        = string
  default     = "app-url-map"
}

variable "main_domain" {
  description = "Primary domain for the self-signed template TLS certificate CN."
  type        = string
  default     = "example.com"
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

variable "lb_cert_trigger" {
  description = "Change this string to rotate the self-signed template SSL certificate."
  type        = string
  default     = "1"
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

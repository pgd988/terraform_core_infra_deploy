variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "chart_version" {
  description = "Pinned Helm chart version for opentelemetry-collector."
  type        = string
  default     = "0.93.1"
}

variable "otel_sampling_percentage" {
  description = "Probabilistic sampling percentage for healthy traces."
  type        = number
  default     = 10
}

variable "trace_latency_threshold_ms" {
  description = "High-latency tail-sampling threshold in milliseconds."
  type        = number
  default     = 100
}

variable "enable_randomized_sampling" {
  description = "Enable probabilistic trace sampling in addition to error and high-latency policies."
  type        = bool
  default     = false
}

variable "node_selector_env" {
  description = "Node selector env label for OpenTelemetry Collector pods."
  type        = string
  default     = "default"
}

variable "resources_requests_cpu" {
  type    = string
  default = "100m"
}

variable "resources_requests_memory" {
  type    = string
  default = "128Mi"
}

variable "resources_limits_cpu" {
  type    = string
  default = "250m"
}

variable "resources_limits_memory" {
  type    = string
  default = "512Mi"
}

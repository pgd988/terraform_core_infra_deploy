locals {
  otel_values = {
    mode = "deployment"
    image = {
      repository = "otel/opentelemetry-collector-contrib"
    }
    serviceAccount = {
      create = false
      name   = "otel-collector"
    }
    nodeSelector = {
      env = var.node_selector_env
    }
    resources = {
      requests = {
        cpu    = var.resources_requests_cpu
        memory = var.resources_requests_memory
      }
      limits = {
        cpu    = var.resources_limits_cpu
        memory = var.resources_limits_memory
      }
    }
    useGOMEMLIMIT = true
    config = {
      receivers = {
        otlp = {
          protocols = {
            grpc = {}
            http = {}
          }
        }
      }
      processors = {
        memory_limiter = {
          check_interval         = "1s"
          limit_percentage       = 80
          spike_limit_percentage = 20
        }
        tail_sampling = {
          decision_wait               = "10s"
          num_traces                  = 50000
          expected_new_traces_per_sec = 1000
          policies = concat(
            [
              {
                name = "errors-policy"
                type = "status_code"
                status_code = {
                  status_codes = ["ERROR"]
                }
              },
              {
                name = "high-latency-policy"
                type = "latency"
                latency = {
                  threshold_ms = var.trace_latency_threshold_ms
                }
              }
            ],
            var.enable_randomized_sampling && var.otel_sampling_percentage > 0 ? [
              {
                name = "randomized-policy"
                type = "probabilistic"
                probabilistic = {
                  sampling_percentage = var.otel_sampling_percentage
                }
              }
            ] : []
          )
        }
        batch = {}
      }
      exporters = {
        googlecloud = {}
      }
      service = {
        pipelines = {
          traces = {
            receivers  = ["otlp"]
            processors = ["memory_limiter", "tail_sampling", "batch"]
            exporters  = ["googlecloud"]
          }
        }
      }
    }
  }
}

resource "helm_release" "otel_collector" {
  name            = "opentelemetry-collector"
  repository      = "https://open-telemetry.github.io/opentelemetry-helm-charts"
  chart           = "opentelemetry-collector"
  namespace       = kubernetes_namespace_v1.opentelemetry.metadata[0].name
  version         = var.chart_version
  cleanup_on_fail = true

  values = [yamlencode(local.otel_values)]

  depends_on = [
    kubernetes_service_account_v1.otel_collector,
    google_service_account_iam_member.otel_collector_workload_identity
  ]
}

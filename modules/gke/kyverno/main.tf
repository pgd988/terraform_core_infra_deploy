resource "helm_release" "kyverno" {
  count = var.enable_kyverno ? 1 : 0

  name             = "kyverno"
  repository       = "https://kyverno.github.io/kyverno/"
  chart            = "kyverno"
  version          = var.kyverno_chart_version
  namespace        = "kyverno"
  create_namespace = true
  cleanup_on_fail  = true

  set {
    name  = "global.nodeSelector.env"
    value = var.node_selector_env
  }

  set {
    name  = "nodeSelector.env"
    value = var.node_selector_env
  }
}

resource "helm_release" "kyverno_policies" {
  count = var.enable_kyverno ? 1 : 0

  name            = "kyverno-policies"
  chart           = "${path.module}/../helm/helm/kyverno-policies"
  namespace       = "kyverno"
  cleanup_on_fail = true

  set {
    name  = "mode"
    value = title(lower(var.kyverno_mode))
  }

  depends_on = [
    helm_release.kyverno
  ]
}

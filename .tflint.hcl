config {
  format = "compact"
}

plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

plugin "google" {
  enabled = true
  version = "0.41.0"
  source  = "github.com/terraform-linters/tflint-ruleset-google"
}

# Root deploy/ layers declare providers inherited by child modules (e.g., kubernetes, helm,
# google-beta, random) so root .terraform.lock.hcl files stay deterministic.
rule "terraform_unused_required_providers" {
  enabled = false
}

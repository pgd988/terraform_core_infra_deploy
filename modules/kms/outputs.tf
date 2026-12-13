output "kms_key_id" {
  description = "Resource ID of the Cloud KMS CryptoKey (if enabled)."
  value       = var.enable_cmek ? google_kms_crypto_key.cmek_key[0].id : null
}

output "kms_keyring_id" {
  description = "Resource ID of the Cloud KMS KeyRing (if enabled)."
  value       = var.enable_cmek ? google_kms_key_ring.cmek_keyring[0].id : null
}

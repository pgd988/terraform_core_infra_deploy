data "google_project" "project" {
  project_id = var.project_id
}

resource "random_id" "kms_suffix" {
  byte_length = 4
}

resource "google_kms_key_ring" "cmek_keyring" {
  count    = var.enable_cmek ? 1 : 0
  project  = var.project_id
  name     = "${var.keyring_name_prefix}-${random_id.kms_suffix.hex}"
  location = var.region
}

resource "google_kms_crypto_key" "cmek_key" {
  count           = var.enable_cmek ? 1 : 0
  name            = var.key_name
  key_ring        = google_kms_key_ring.cmek_keyring[0].id
  purpose         = "ENCRYPT_DECRYPT"
  rotation_period = var.rotation_period

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_kms_crypto_key_iam_member" "compute_engine_kms" {
  count         = var.enable_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.cmek_key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:service-${data.google_project.project.number}@compute-system.iam.gserviceaccount.com"
}

resource "google_kms_crypto_key_iam_member" "gke_kms" {
  count         = var.enable_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.cmek_key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:service-${data.google_project.project.number}@container-engine-robot.iam.gserviceaccount.com"
}

resource "google_kms_crypto_key_iam_member" "artifact_registry_kms" {
  count         = var.enable_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.cmek_key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-artifactregistry.iam.gserviceaccount.com"
}

resource "google_kms_crypto_key_iam_member" "cloud_sql_kms" {
  count         = var.enable_cmek ? 1 : 0
  crypto_key_id = google_kms_crypto_key.cmek_key[0].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-cloud-sql.iam.gserviceaccount.com"
}

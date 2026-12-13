output "bucket" {
  description = "The created GCS bucket resource."
  value       = google_storage_bucket.bucket
}

output "name" {
  description = "Bucket name."
  value       = google_storage_bucket.bucket.name
}

output "id" {
  description = "Bucket resource ID."
  value       = google_storage_bucket.bucket.id
}

output "url" {
  description = "gs:// URL of the bucket."
  value       = google_storage_bucket.bucket.url
}

output "self_link" {
  description = "Self-link URI of the bucket."
  value       = google_storage_bucket.bucket.self_link
}

output "location" {
  description = "Bucket location."
  value       = google_storage_bucket.bucket.location
}

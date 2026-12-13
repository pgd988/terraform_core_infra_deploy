output "bucket_urls" {
  description = "Map of bucket keys to gs:// URLs."
  value       = { for k, m in module.buckets : k => m.url }
}

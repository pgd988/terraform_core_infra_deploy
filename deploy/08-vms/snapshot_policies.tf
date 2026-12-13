# Compute Engine Disk Snapshot Schedule Policy
resource "google_compute_resource_policy" "default_daily" {
  count   = var.enable_default_snapshot_schedule ? 1 : 0
  name    = "default-daily-snapshots"
  project = var.project_id
  region  = var.region

  snapshot_schedule_policy {
    schedule {
      daily_schedule {
        days_in_cycle = 1
        start_time    = var.snapshot_schedule_start_time
      }
    }

    retention_policy {
      max_retention_days    = var.snapshot_retention_days
      on_source_disk_delete = "KEEP_AUTO_SNAPSHOTS"
    }

    snapshot_properties {
      labels            = local.common_labels
      storage_locations = [var.region]
      guest_flush       = false
    }
  }
}

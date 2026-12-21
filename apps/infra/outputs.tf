output "ui_bucket" {
  description = "GCS bucket for live site upload"
  value = google_storage_folder.site_live.bucket
}

output "ui_folder" {
  description = "GCS bucket folder for live site upload"
  value = google_storage_folder.site_live.name
}
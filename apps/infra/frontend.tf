resource "google_storage_folder" "cfg_frontend" {
  bucket = google_storage_bucket.config.name
  name   = "frontend/"
}

resource "google_storage_folder" "cfg_frontend_caddy" {
  bucket = google_storage_bucket.config.name
  name   = "${google_storage_folder.cfg_frontend.name}caddy/"
}

resource "google_storage_bucket_object" "cfg_frontend_caddyfile" {
  bucket  = google_storage_folder.cfg_frontend_caddy.bucket
  name    = "${google_storage_folder.cfg_frontend_caddy.name}Caddyfile"
  content = templatefile("${path.module}/config/frontend/caddy/Caddyfile.tftpl", {})
}

resource "google_storage_bucket" "site" {
  name     = "drop-radio-static-site"
  location = "US"
}

resource "google_storage_folder" "backup_site" {
  bucket = google_storage_bucket.site.name
  name   = "live-/"
}

resource "google_storage_folder" "live_site" {
  bucket        = google_storage_bucket.site.name
  name          = "live/"
  force_destroy = true
}

resource "google_storage_bucket_object" "live_site_contents" {
  bucket   = google_storage_folder.live_site.bucket
  for_each = fileset("${path.module}../ui/dist", "**")
  name     = "${google_storage_folder.live_site.name}${each.value}"
  source = "${path.module}../ui/dist/${each.value}"
}

resource "google_cloud_run_v2_service" "frontend" {
  name     = "drop-radio-frontend"
  location = var.default_region
  ingress  = "INGRESS_TRAFFIC_ALL"
  template {
    scaling {
      min_instance_count = 1
      max_instance_count = 1
    }
    containers {
      image = "caddy:2-alpine"
      resources {
        startup_cpu_boost = true
        cpu_idle          = true
      }
      volume_mounts {
        name       = "static_conf"
        mount_path = "/etc/caddy/"
      }
      volume_mounts {
        name       = "static_site"
        mount_path = "/srv/"
      }
      volume_mounts {
        name       = "caddy_data"
        mount_path = "/data/"
      }
      volume_mounts {
        name       = "caddy_conf"
        mount_path = "/config/"
      }
    }
    volumes {
      name = "static_conf"
      gcs {
        bucket        = google_storage_folder.cfg_frontend_caddy.bucket
        read_only     = true
        mount_options = ["only-dir=${google_storage_folder.cfg_frontend_caddy.name}"]
      }
    }
    volumes {
      name = "static_site"
      gcs {
        bucket        = google_storage_folder.live_site.bucket
        read_only     = true
        mount_options = ["only-dir=${google_storage_folder.live_site.name}"]
      }
    }
    volumes {
      name = "caddy_data"
    }
    volumes {
      name = "caddy_conf"
    }
  }
  depends_on = [google_storage_bucket_object.cfg_frontend_caddyfile, google_storage_bucket_object.live_site_contents]
}

resource "google_cloud_run_domain_mapping" "frontend-mapping" {
  name     = var.default_domain
  location = google_cloud_run_v2_service.frontend.location
  metadata {
    namespace = var.project_id
  }
  spec {
    route_name = google_cloud_run_v2_service.frontend.name
  }
}
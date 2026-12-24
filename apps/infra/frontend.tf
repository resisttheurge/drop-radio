resource "google_storage_folder" "cfg_frontend" {
  bucket = google_storage_bucket.config.name
  name   = "frontend/"
}

resource "google_storage_folder" "cfg_frontend_caddy" {
  bucket = google_storage_folder.cfg_frontend.bucket
  name   = "${google_storage_folder.cfg_frontend.name}caddy/"
}

resource "google_storage_bucket_object" "cfg_frontend_caddy" {
  bucket  = google_storage_folder.cfg_frontend_caddy.bucket
  name    = "${google_storage_folder.cfg_frontend_caddy.name}Caddyfile"
  content = <<-EOT
    {
      auto_https off
    }

    :${local.ui_web_port} {
      encode
      root /srv
      
      route {
        try_files {path} /index.html
        header /index.html Cache-Control "public, max-age=0, must-revalidate"
      }

      file_server
    } 
    EOT
}

resource "random_id" "site" {
  prefix      = "-"
  byte_length = 4
}

resource "google_storage_bucket" "site" {
  name                        = "${local.env_prefix}drop-radio-site${random_id.site.hex}"
  location                    = var.default_multiregion
  uniform_bucket_level_access = true
  hierarchical_namespace {
    enabled = true
  }
}

resource "google_storage_folder" "site_live" {
  bucket = google_storage_bucket.site.name
  name   = "live/"
}

resource "google_storage_bucket_iam_member" "runner_site_upload" {
  bucket = google_storage_bucket.site.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:opentofu-runner@drop-radio.iam.gserviceaccount.com"
}

resource "google_cloud_run_v2_service" "frontend" {
  name                = "${local.env_prefix}frontend"
  location            = var.default_region
  ingress             = "INGRESS_TRAFFIC_ALL"
  deletion_policy     = local.is_live ? "PREVENT" : "DELETE"
  deletion_protection = local.is_live
  template {
    scaling {
      min_instance_count = local.is_live ? 1 : 0
      max_instance_count = 1
    }
    containers {
      image = "caddy:2-alpine"
      name  = "serve"
      ports {
        container_port = local.ui_web_port
      }
      volume_mounts {
        name       = "static-site"
        mount_path = "/srv"
      }
      volume_mounts {
        name       = "caddy-config"
        mount_path = "/etc/caddy/"
      }
      volume_mounts {
        name       = "caddy-config-internal"
        mount_path = "/config"
      }
      volume_mounts {
        name       = "caddy-data"
        mount_path = "/data"
      }
      resources {
        cpu_idle          = true
        startup_cpu_boost = true
      }
    }
    volumes {
      name = "static-site"
      gcs {
        bucket        = google_storage_folder.site_live.bucket
        read_only     = true
        mount_options = ["only-dir=${google_storage_folder.site_live.name}"]
      }
    }
    volumes {
      name = "caddy-config"
      gcs {
        bucket        = google_storage_folder.site_live.bucket
        read_only     = true
        mount_options = ["only-dir=${google_storage_folder.site_live.name}"]
      }
    }
    volumes {
      name = "caddy-config-internal"
    }
    volumes {
      name = "caddy-data"
    }
  }
}

resource "google_dns_record_set" "frontend_mapping" {
  for_each     = toset(local.ui_domains)
  managed_zone = join("-", reverse(slice(reverse(split(".", each.key)), 0, 2)))
  name         = "${each.key}."
  type         = "CNAME"
  ttl          = 300
  rrdatas      = ["ghs.googlehosted.com."]
}

resource "google_cloud_run_domain_mapping" "frontend_mapping" {
  depends_on = [google_dns_record_set.frontend_mapping]
  for_each   = toset(local.ui_domains)
  name       = each.key
  location   = google_cloud_run_v2_service.frontend.location
  metadata {
    namespace = var.project_id
  }
  spec {
    route_name = google_cloud_run_v2_service.frontend.name
  }
}


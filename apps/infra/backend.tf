resource "google_storage_folder" "cfg_backend" {
  bucket = google_storage_bucket.config.name
  name   = "backend/"
}

resource "google_storage_folder" "cfg_backend_traefik_static" {
  bucket = google_storage_bucket.config.name
  name   = "${google_storage_folder.cfg_backend.name}traefik/static/"
}

resource "google_storage_bucket_object" "cfg_backend_traefik_static" {
  bucket  = google_storage_folder.cfg_backend_traefik_static.bucket
  name    = "${google_storage_folder.cfg_backend_traefik_static.name}traefik.yml"
  content = templatefile("${path.module}/config/frontend/caddy/traefik.yml.tftpl", {})
}

resource "google_storage_folder" "cfg_backend_traefik_dynamic" {
  bucket = google_storage_bucket.config.name
  name   = "${google_storage_folder.cfg_backend.name}traefik/dynamic/"
}

resource "google_storage_folder" "cfg_backend_mediamtx" {
  bucket = google_storage_bucket.config.name
  name   = "${google_storage_folder.cfg_backend.name}mediamtx/"
}

resource "google_storage_bucket" "stream_media" {
  name     = "drop-radio-stream-media"
  location = "US"
}

resource "google_storage_folder" "live_media" {
  bucket = google_storage_bucket.stream_media.name
  name   = "${google_storage_folder.cfg_backend.name}live/"
}

resource "google_cloud_run_v2_service" "backend" {
  name     = "drop-radio-backend"
  location = var.default_region
  ingress  = "INGRESS_TRAFFIC_ALL"
  template {
    scaling {
      min_instance_count = 0
      max_instance_count = 1
    }
    containers {
      image = "traefik:3.8"
      name  = "proxy"
      ports {
        container_port = 80
      }
      volume_mounts {
        name       = "traefik-static"
        mount_path = "/etc/traefik/"
      }
      volume_mounts {
        name       = "traefik-dynamic"
        mount_path = "/etc/traefik_dynamic/"
      }
      resources {
        cpu_idle          = false
        startup_cpu_boost = true
      }
    }
    containers {
      image = "mediamtx:1"
      name  = "relay"
      volume_mounts {
        name       = "mediamtx"
        mount_path = "/etc/mediamtx/"
      }
      resources {
        cpu_idle          = false
        startup_cpu_boost = true
      }
    }
    containers {
      image = "us-central1-docker.pkg.dev/drop-radio/ghcr/resisttheurge/drop-radio-server"
      volume_mounts {
        name       = "stream-media"
        mount_path = "/usr/app/share/drop-radio-server/"
      }
      resources {
        cpu_idle          = false
        startup_cpu_boost = true
      }
    }
    volumes {
      name = "traefik-static"
      gcs {
        bucket        = google_storage_folder.cfg_backend_traefik_static.bucket
        read_only     = true
        mount_options = ["only-dir=${google_storage_folder.cfg_backend_traefik_static.name}"]
      }
    }
    volumes {
      name = "traefik-dynamic"
      gcs {
        bucket        = google_storage_folder.cfg_backend_traefik_dynamic.bucket
        read_only     = true
        mount_options = ["only-dir=${google_storage_folder.cfg_backend_traefik_dynamic.name}"]
      }
    }
    volumes {
      name = "mediamtx"
      gcs {
        bucket        = google_storage_folder.cfg_backend_mediamtx.bucket
        read_only     = true
        mount_options = ["only-dir=${google_storage_folder.cfg_backend_mediamtx.name}"]
      }
    }
    volumes {
      name = "stream-media"
      gcs {
        bucket        = google_storage_folder.live_media.bucket
        read_only     = true
        mount_options = ["only-dir=${google_storage_folder.live_media.name}"]
      }
    }
  }
}

resource "google_cloud_run_domain_mapping" "backend-mapping" {
  name     = "server.${var.default_domain}"
  location = google_cloud_run_v2_service.backend.location
  metadata {
    namespace = var.project_id
  }
  spec {
    route_name = google_cloud_run_v2_service.backend.name
  }
}
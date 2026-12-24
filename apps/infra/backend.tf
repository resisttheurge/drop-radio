resource "google_storage_folder" "cfg_backend" {
  bucket = google_storage_bucket.config.name
  name   = "backend/"
}

resource "google_storage_folder" "cfg_backend_traefik_static" {
  bucket = google_storage_bucket.config.name
  name   = "${google_storage_folder.cfg_backend.name}traefik-static/"
}

resource "google_storage_bucket_object" "cfg_backend_traefik_static" {
  bucket = google_storage_folder.cfg_backend_traefik_static.bucket
  name   = "${google_storage_folder.cfg_backend_traefik_static.name}traefik.yml"
  content = yamlencode({
    api = {
      dashboard = !local.is_live
    }
    entryPoints = {
      web = {
        address = ":${local.proxy_web_port}"
      }
    }
    providers = {
      file = {
        filename = "/etc/traefik_dynamic/dynamic.yml"
      }
    }
  })
}

resource "google_storage_folder" "cfg_backend_traefik_dynamic" {
  bucket = google_storage_bucket.config.name
  name   = "${google_storage_folder.cfg_backend.name}traefik-dynamic/"
}

resource "google_storage_bucket_object" "cfg_backend_traefik_dynamic" {
  bucket = google_storage_folder.cfg_backend_traefik_dynamic.bucket
  name   = "${google_storage_folder.cfg_backend_traefik_dynamic.name}dynamic.yml"
  content = yamlencode({
    http = {
      routers = {
        hls_router = {
          rule        = join(" || ", [for tld in local.stream_domains : "Host(`${tld}`)"])
          entryPoints = ["web"]
          service     = "stream"
        }
        api_router = {
          rule        = join(" || ", [for tld in local.server_domains : "Host(`${tld}`)"])
          entryPoints = ["web"]
          service     = "api"
        }
      }
      services = {
        stream = {
          loadBalancer = {
            servers = [{
              url = "http://127.0.0.1:${local.stream_hls_port}"
            }]
          }
        }
        api = {
          loadBalancer = {
            servers = [{
              url = "http://127.0.0.1:${local.server_api_port}"
            }]
          }
        }
      }
    }
  })
}

resource "google_storage_folder" "cfg_backend_mediamtx" {
  bucket = google_storage_bucket.config.name
  name   = "${google_storage_folder.cfg_backend.name}mediamtx/"
}

resource "google_storage_bucket_object" "cfg_backend_mediamtx" {
  bucket = google_storage_folder.cfg_backend_mediamtx.bucket
  name   = "${google_storage_folder.cfg_backend_mediamtx.name}mediamtx.yml"
  content = yamlencode({
    logLevel        = "info"
    logDestinations = ["stdout"]
    logStructured   = true
    dumpPackets     = false

    authMethod = "internal"
    authInternalUsers = [{
      user = "any"
      ips  = []
      permissions = [{
        action = "read"
        path   = ""
      }]
      }, {
      user = "any"
      ips  = ["127.0.0.1", "::1"]
      permissions = [{
        action = "publish"
        path   = ""
      }]
    }]

    api      = false
    metrics  = false
    pprof    = false
    playback = false
    rtsp     = false
    webrtc   = false
    srt      = false
    moq      = false

    rtmp           = true
    rtmpEncryption = "no"
    rtmpAddress    = local.stream_rtmp_port


    hls        = true
    hlsAddress = local.stream_hls_port
    hlsEncryption : false
    hlsAllowOrigins   = ["*"]
    hlsTrustedProxies = ["127.0.0.1"]
    hlsAlwaysRemux    = true
    hlsVariant        = "fmp4"

    paths = {
      live = {
        alwaysAvailable = true
        alwaysAvailableTracks = [{
          codec        = "MPEG4Audio"
          sampleRate   = 44100
          channelCount = 2
        }]
      }
    }
  })
}

resource "random_id" "media" {
  prefix      = "-"
  byte_length = 4
}

resource "google_storage_bucket" "stream_media" {
  name                        = "${local.env_prefix}drop-radio-stream-media${random_id.media.hex}"
  location                    = var.default_multiregion
  uniform_bucket_level_access = true
  hierarchical_namespace {
    enabled = true
  }
}

resource "google_storage_folder" "live_media" {
  bucket = google_storage_bucket.stream_media.name
  name   = "live/"
}

resource "google_cloud_run_v2_service" "backend" {
  name                = "${local.env_prefix}backend"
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
      image = "traefik:${local.traefik_version}"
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
      image = "bluenviron/mediamtx:${local.mediamtx_version}"
      name  = "stream"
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
      image = var.server_image_digest != "" ? "us-central1-docker.pkg.dev/drop-radio/ghcr/resisttheurge/drop-radio-server@${var.server_image_digest}" : "us-central1-docker.pkg.dev/drop-radio/ghcr/resisttheurge/drop-radio-server:${var.server_image_tag}"
      name  = "api"
      env {
        name  = "RTMP_URL"
        value = "rtmp://127.0.0.1:${local.stream_rtmp_port}"
      }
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

resource "google_dns_record_set" "backend_mapping" {
  for_each     = toset(concat(local.stream_domains, local.server_domains))
  managed_zone = join("-", reverse(slice(reverse(split(".", each.key)), 0, 2)))
  name         = "${each.key}."
  type         = "CNAME"
  ttl          = 300
  rrdatas      = ["ghs.googlehosted.com."]
}

resource "google_cloud_run_domain_mapping" "backend_mapping" {
  depends_on = [google_dns_record_set.backend_mapping]
  for_each   = toset(concat(local.stream_domains, local.server_domains))
  name       = each.key
  location   = google_cloud_run_v2_service.backend.location
  metadata {
    namespace = var.project_id
  }
  spec {
    route_name = google_cloud_run_v2_service.backend.name
  }
}

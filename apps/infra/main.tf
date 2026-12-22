terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12.0"
    }
  }
  backend "gcs" {
    bucket                      = "drop-state"
    prefix                      = "tofu/state"
    impersonate_service_account = "opentofu-runner@drop-radio.iam.gserviceaccount.com"
  }
}

language {
  compatible_with {
    opentofu = "~> 1.13.11"
  }
}

provider "google" {
  project = var.project_id
  region  = var.default_region
  zone    = var.default_zone
  default_labels = {
    "env" = local.env
  }
}

resource "google_storage_bucket" "config" {
  name     = "${local.env_prefix}config"
  location = var.default_multiregion
  hierarchical_namespace {
    enabled = true
  }
}
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12.0"
    }
    random = {
      source  = "opentofu/random"
      version = "~> 3.9.1"
    }

  }
  backend "gcs" {
    bucket = "drop-state"
    prefix = "tofu/state"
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

provider "random" {

}

resource "random_id" "config" {
  prefix      = "-"
  byte_length = 4
}

resource "google_storage_bucket" "config" {
  name                        = "${local.env_prefix}drop-radio-config${random_id.config.hex}"
  location                    = var.default_multiregion
  uniform_bucket_level_access = true
  hierarchical_namespace {
    enabled = true
  }
}
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "8.12.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.default_region
  zone    = var.default_zone
}

resource "google_compute_network" "vpc_network" {
  name = "drop-radio-network"
}

resource "google_storage_bucket" "config" {
  name                        = "drop-radio-configuration"
  location                    = "US"
  uniform_bucket_level_access = true
  hierarchical_namespace {
    enabled = true
  }
}


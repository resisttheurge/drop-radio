variable "project_id" {
  description = "GCP project id"
  type        = string
  default     = "drop-radio"
}

variable "default_multiregion" {
  description = "Default GCP multiregion"
  type        = string
  default     = "US"
}

variable "default_region" {
  description = "Default GCP region"
  type        = string
  default     = "us-central1"
}

variable "default_zone" {
  description = "Default GCP zone"
  type        = string
  default     = "us-central1-c"
}

variable "server_image_tag" {
  description = "Image tag to use for the drop-radio-server image"
  type        = string
  default     = "development"
}

variable "server_image_digest" {
  description = "OCI digest pinning the exact drop-radio-server artifact to deploy (set by CI)"
  type        = string
  default     = ""
}
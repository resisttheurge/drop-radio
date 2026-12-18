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

variable "default_domain" {
  description = "Default domain for the project"
  type        = string
  default     = "dropradio.info"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}
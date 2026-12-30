terraform {
  required_version = ">= 1.6.0" # OpenTofu 1.6+ works too

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0, < 8.0"
    }
  }
}

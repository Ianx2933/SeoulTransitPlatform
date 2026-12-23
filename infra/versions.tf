terraform {
  required_version = ">= 1.7"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
  }

  backend "gcs" {
    bucket = "seoul-transit-prod-tfstate"
    prefix = "prod"
  }
}

provider "google" {
  project               = "seoul-transit-prod"
  region                = "asia-northeast3"
  billing_project       = "seoul-transit-prod"
  user_project_override = true
}

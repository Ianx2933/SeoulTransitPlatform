resource "google_service_account" "api_sa" {
  account_id                   = "transit-api-sa"
  create_ignore_already_exists = null
  deletion_policy              = "DELETE"
  description                  = null
  disabled                     = false
  display_name                 = "transit-api runtime"
  project                      = "seoul-transit-prod"
}

resource "google_service_account" "collector_sa" {
  account_id                   = "transit-collector-sa"
  create_ignore_already_exists = null
  deletion_policy              = "DELETE"
  description                  = null
  disabled                     = false
  display_name                 = "transit-collector runtime"
  project                      = "seoul-transit-prod"
}

resource "google_service_account" "github_deployer" {
  account_id                   = "github-deployer"
  create_ignore_already_exists = null
  deletion_policy              = "DELETE"
  description                  = null
  disabled                     = false
  display_name                 = "GitHub Actions deployer"
  project                      = "seoul-transit-prod"
}

resource "google_service_account" "prediction_sa" {
  account_id                   = "transit-prediction-sa"
  create_ignore_already_exists = null
  deletion_policy              = "DELETE"
  description                  = null
  disabled                     = false
  display_name                 = "transit-prediction runtime"
  project                      = "seoul-transit-prod"
}

resource "google_service_account" "scheduler_sa" {
  account_id                   = "transit-scheduler-sa"
  create_ignore_already_exists = null
  deletion_policy              = "DELETE"
  description                  = null
  disabled                     = false
  display_name                 = "scheduler invoker for transit-collector"
  project                      = "seoul-transit-prod"
}

resource "google_service_account" "warehouse_sa" {
  account_id                   = "transit-warehouse-sa"
  create_ignore_already_exists = null
  deletion_policy              = "DELETE"
  description                  = null
  disabled                     = false
  display_name                 = "Transit warehouse job"
  project                      = "seoul-transit-prod"
}

resource "google_service_account" "workflow_sa" {
  account_id                   = "transit-workflow-sa"
  create_ignore_already_exists = null
  deletion_policy              = "DELETE"
  description                  = null
  disabled                     = false
  display_name                 = "Transit weekly pipeline"
  project                      = "seoul-transit-prod"
}

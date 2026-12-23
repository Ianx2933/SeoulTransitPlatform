resource "google_cloud_scheduler_job" "db_export_weekly" {
  attempt_deadline = "180s"
  deletion_policy  = "DELETE"
  description      = null
  name             = "transit-db-export-weekly"
  paused           = false
  project          = "seoul-transit-prod"
  region           = "asia-northeast3"
  schedule         = "23 4 * * 0"
  time_zone        = "Asia/Seoul"
  http_target {
    body = "e30="
    headers = {
      Content-Type = "application/json"
    }
    http_method = "POST"
    uri         = "https://workflowexecutions.googleapis.com/v1/projects/seoul-transit-prod/locations/asia-northeast3/workflows/transit-db-export/executions"
    oauth_token {
      scope                 = "https://www.googleapis.com/auth/cloud-platform"
      service_account_email = "transit-workflow-sa@seoul-transit-prod.iam.gserviceaccount.com"
    }
  }
  retry_config {
    max_backoff_duration = "3600s"
    max_doublings        = 5
    max_retry_duration   = "0s"
    min_backoff_duration = "5s"
    retry_count          = 0
  }
}

resource "google_cloud_scheduler_job" "pipeline_weekly" {
  attempt_deadline = "180s"
  deletion_policy  = "DELETE"
  description      = null
  name             = "transit-pipeline-weekly"
  paused           = false
  project          = "seoul-transit-prod"
  region           = "asia-northeast3"
  schedule         = "17 5 * * 2"
  time_zone        = "Asia/Seoul"
  http_target {
    body        = "e30="
    headers     = {}
    http_method = "POST"
    uri         = "https://workflowexecutions.googleapis.com/v1/projects/seoul-transit-prod/locations/asia-northeast3/workflows/transit-pipeline/executions"
    oauth_token {
      scope                 = "https://www.googleapis.com/auth/cloud-platform"
      service_account_email = "transit-workflow-sa@seoul-transit-prod.iam.gserviceaccount.com"
    }
  }
  retry_config {
    max_backoff_duration = "3600s"
    max_doublings        = 5
    max_retry_duration   = "0s"
    min_backoff_duration = "5s"
    retry_count          = 0
  }
}

resource "google_monitoring_alert_policy" "db_export_run_failed" {
  combiner              = "OR"
  deletion_policy       = "DELETE"
  display_name          = "transit-db-export run did not succeed"
  enabled               = true
  notification_channels = ["projects/seoul-transit-prod/notificationChannels/7710760525673077496"]
  project               = "seoul-transit-prod"
  severity              = null
  user_labels           = {}
  alert_strategy {
    auto_close           = "604800s"
    notification_prompts = []
  }
  conditions {
    display_name = "transit-db-export execution finished FAILED or CANCELLED"
    condition_threshold {
      comparison              = "COMPARISON_GT"
      denominator_filter      = null
      duration                = "0s"
      evaluation_missing_data = null
      filter                  = "resource.type = \"workflows.googleapis.com/Workflow\" AND resource.labels.workflow_id = \"transit-db-export\" AND metric.type = \"workflows.googleapis.com/finished_execution_count\" AND metric.labels.status != \"SUCCEEDED\""
      threshold_value         = 0
      aggregations {
        alignment_period     = "300s"
        cross_series_reducer = null
        group_by_fields      = []
        per_series_aligner   = "ALIGN_DELTA"
      }
      trigger {
        count   = 1
        percent = 0
      }
    }
  }
  documentation {
    content   = "The weekly Cloud SQL export did not finish, or the file was under 500 MB.\n\n1. See why:\n   `gcloud workflows executions list transit-db-export --location asia-northeast3 --project seoul-transit-prod --limit 1 --format=\"value(state,error.payload)\"`\n2. Check whether another operation held the instance:\n   `gcloud sql operations list --instance transit-db --project seoul-transit-prod --limit 5`\n3. Run it again once the instance is free:\n   `gcloud workflows execute transit-db-export --location asia-northeast3 --project seoul-transit-prod`"
    mime_type = "text/markdown"
    subject   = null
  }
}

resource "google_monitoring_alert_policy" "db_export_trigger_failed" {
  combiner              = "OR"
  deletion_policy       = "DELETE"
  display_name          = "transit-db-export-weekly trigger failed"
  enabled               = true
  notification_channels = ["projects/seoul-transit-prod/notificationChannels/7710760525673077496"]
  project               = "seoul-transit-prod"
  severity              = null
  user_labels           = {}
  alert_strategy {
    auto_close           = "604800s"
    notification_prompts = []
    notification_rate_limit {
      period = "3600s"
    }
  }
  conditions {
    display_name = "Cloud Scheduler could not start transit-db-export"
    condition_matched_log {
      filter           = "resource.type=\"cloud_scheduler_job\" AND resource.labels.job_id=\"transit-db-export-weekly\" AND severity>=ERROR"
      label_extractors = {}
    }
  }
  documentation {
    content   = "Cloud Scheduler failed to start the weekly database export, so no export took place.\n\n`gcloud scheduler jobs describe transit-db-export-weekly --location asia-northeast3 --project seoul-transit-prod --format=\"value(status,lastAttemptTime)\"`\n\nA permission error usually means `transit-workflow-sa` lost `roles/workflows.invoker`."
    mime_type = "text/markdown"
    subject   = null
  }
}

resource "google_monitoring_alert_policy" "pipeline_run_failed" {
  combiner              = "OR"
  deletion_policy       = "DELETE"
  display_name          = "transit-pipeline run did not succeed"
  enabled               = true
  notification_channels = ["projects/seoul-transit-prod/notificationChannels/7710760525673077496"]
  project               = "seoul-transit-prod"
  severity              = null
  user_labels           = {}
  alert_strategy {
    auto_close           = "604800s"
    notification_prompts = []
  }
  conditions {
    display_name = "transit-pipeline execution finished FAILED or CANCELLED"
    condition_threshold {
      comparison              = "COMPARISON_GT"
      denominator_filter      = null
      duration                = "0s"
      evaluation_missing_data = null
      filter                  = "resource.type = \"workflows.googleapis.com/Workflow\" AND resource.labels.workflow_id = \"transit-pipeline\" AND metric.type = \"workflows.googleapis.com/finished_execution_count\" AND metric.labels.status != \"SUCCEEDED\""
      threshold_value         = 0
      aggregations {
        alignment_period     = "300s"
        cross_series_reducer = null
        group_by_fields      = []
        per_series_aligner   = "ALIGN_DELTA"
      }
      trigger {
        count   = 1
        percent = 0
      }
    }
  }
  documentation {
    content   = "The weekly pipeline ended without success.\n\n1. Check the database tier first; it should be `db-f1-micro`:\n   `gcloud sql instances describe transit-db --project seoul-transit-prod --format=\"value(settings.tier,state)\"`\n2. Find the failed step:\n   `gcloud workflows executions list transit-pipeline --location asia-northeast3 --project seoul-transit-prod --limit 1`\n   `gcloud run jobs executions list --region asia-northeast3 --project seoul-transit-prod --limit 10 --sort-by=\"~metadata.creationTimestamp\"`\n3. After fixing, rerun with `--data '{\"force\":true}'`."
    mime_type = "text/markdown"
    subject   = null
  }
}

resource "google_monitoring_alert_policy" "pipeline_trigger_failed" {
  combiner              = "OR"
  deletion_policy       = "DELETE"
  display_name          = "transit-pipeline-weekly trigger failed"
  enabled               = true
  notification_channels = ["projects/seoul-transit-prod/notificationChannels/7710760525673077496"]
  project               = "seoul-transit-prod"
  severity              = null
  user_labels           = {}
  alert_strategy {
    auto_close           = "604800s"
    notification_prompts = []
    notification_rate_limit {
      period = "3600s"
    }
  }
  conditions {
    display_name = "Cloud Scheduler could not start transit-pipeline"
    condition_matched_log {
      filter           = "resource.type=\"cloud_scheduler_job\" AND resource.labels.job_id=\"transit-pipeline-weekly\" AND severity>=ERROR"
      label_extractors = {}
    }
  }
  documentation {
    content   = "Cloud Scheduler failed to start the weekly workflow, so no run took place.\n\n`gcloud scheduler jobs describe transit-pipeline-weekly --location asia-northeast3 --project seoul-transit-prod --format=\"value(status,lastAttemptTime)\"`\n\nA permission error usually means `transit-workflow-sa` lost `roles/workflows.invoker`."
    mime_type = "text/markdown"
    subject   = null
  }
}

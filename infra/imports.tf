# Existing resources brought under Terraform. Nothing here creates anything.
# Workflows are left out: the provider cannot import them. They are deployed from
# ops/workflows/*.yaml with gcloud workflows deploy.

# Cloud Run services

import {
  to = google_cloud_run_v2_service.api
  id = "projects/seoul-transit-prod/locations/asia-northeast3/services/transit-api"
}

import {
  to = google_cloud_run_v2_service.prediction
  id = "projects/seoul-transit-prod/locations/asia-northeast3/services/transit-prediction"
}

# Cloud Run jobs

import {
  to = google_cloud_run_v2_job.bus_route_path
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-bus-route-path"
}

import {
  to = google_cloud_run_v2_job.collector
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-collector"
}

import {
  to = google_cloud_run_v2_job.dow_ratio
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-dow-ratio"
}

import {
  to = google_cloud_run_v2_job.estimate_od
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-estimate-od"
}

import {
  to = google_cloud_run_v2_job.integrated_light
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-integrated-light"
}

import {
  to = google_cloud_run_v2_job.month_day_count
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-month-day-count"
}

import {
  to = google_cloud_run_v2_job.od_collect
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-od-collect"
}

import {
  to = google_cloud_run_v2_job.od_correct
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-od-correct"
}

import {
  to = google_cloud_run_v2_job.od_dong_load
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-od-dong-load"
}

import {
  to = google_cloud_run_v2_job.od_typical_load
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-od-typical-load"
}

import {
  to = google_cloud_run_v2_job.publish
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-publish"
}

import {
  to = google_cloud_run_v2_job.stop_demand
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-stop-demand"
}

import {
  to = google_cloud_run_v2_job.stop_pattern
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-stop-pattern"
}

import {
  to = google_cloud_run_v2_job.validate
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-validate"
}

import {
  to = google_cloud_run_v2_job.warehouse
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-warehouse"
}


# Cloud Scheduler

import {
  to = google_cloud_scheduler_job.pipeline_weekly
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-pipeline-weekly"
}

import {
  to = google_cloud_scheduler_job.db_export_weekly
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-db-export-weekly"
}

# Cloud SQL

import {
  to = google_sql_database_instance.db
  id = "projects/seoul-transit-prod/instances/transit-db"
}

# Buckets (tfstate and _cloudbuild are left out on purpose)

import {
  to = google_storage_bucket.seoul_open_data
  id = "seoul-transit-open-data"
}

import {
  to = google_storage_bucket.seoul_prod_archive
  id = "seoul-transit-prod-archive"
}

import {
  to = google_storage_bucket.seoul_prod_pg_backups
  id = "seoul-transit-prod-pg-backups"
}

import {
  to = google_storage_bucket.seoul_prod_pipeline
  id = "seoul-transit-prod-pipeline"
}

# Artifact Registry

import {
  to = google_artifact_registry_repository.app
  id = "projects/seoul-transit-prod/locations/asia-northeast3/repositories/app"
}

# Service accounts (the Firebase and default compute accounts are Google-made and left out)

import {
  to = google_service_account.api_sa
  id = "projects/seoul-transit-prod/serviceAccounts/transit-api-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_service_account.prediction_sa
  id = "projects/seoul-transit-prod/serviceAccounts/transit-prediction-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_service_account.workflow_sa
  id = "projects/seoul-transit-prod/serviceAccounts/transit-workflow-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_service_account.scheduler_sa
  id = "projects/seoul-transit-prod/serviceAccounts/transit-scheduler-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_service_account.collector_sa
  id = "projects/seoul-transit-prod/serviceAccounts/transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_service_account.warehouse_sa
  id = "projects/seoul-transit-prod/serviceAccounts/transit-warehouse-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_service_account.github_deployer
  id = "projects/seoul-transit-prod/serviceAccounts/github-deployer@seoul-transit-prod.iam.gserviceaccount.com"
}

# Secret Manager: the secrets only, never their values

import {
  to = google_secret_manager_secret.db_password
  id = "projects/seoul-transit-prod/secrets/db-password"
}

import {
  to = google_secret_manager_secret.pipeline_db_url
  id = "projects/seoul-transit-prod/secrets/pipeline-db-url"
}

import {
  to = google_secret_manager_secret.seoul_bus_api_key
  id = "projects/seoul-transit-prod/secrets/seoul-bus-api-key"
}

import {
  to = google_secret_manager_secret.seoul_hourly_api_key
  id = "projects/seoul-transit-prod/secrets/seoul-hourly-api-key"
}

# Alert policies

import {
  to = google_monitoring_alert_policy.pipeline_run_failed
  id = "projects/seoul-transit-prod/alertPolicies/14965832249378760739"
}

import {
  to = google_monitoring_alert_policy.db_export_run_failed
  id = "projects/seoul-transit-prod/alertPolicies/16119924768110481978"
}

import {
  to = google_monitoring_alert_policy.pipeline_trigger_failed
  id = "projects/seoul-transit-prod/alertPolicies/4834207822965680983"
}

import {
  to = google_monitoring_alert_policy.db_export_trigger_failed
  id = "projects/seoul-transit-prod/alertPolicies/7317833974018619948"
}

# Keyless deploys from GitHub Actions

import {
  to = google_iam_workload_identity_pool.github
  id = "projects/seoul-transit-prod/locations/global/workloadIdentityPools/github"
}

import {
  to = google_iam_workload_identity_pool_provider.github
  id = "projects/seoul-transit-prod/locations/global/workloadIdentityPools/github/providers/github"
}

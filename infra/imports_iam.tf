# IAM members that existed before Terraform.

import {
  to = google_project_iam_member.github_deployer_artifactregistry_writer
  id = "seoul-transit-prod roles/artifactregistry.writer serviceAccount:github-deployer@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_project_iam_member.api_cloudsql_client
  id = "seoul-transit-prod roles/cloudsql.client serviceAccount:transit-api-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_project_iam_member.collector_cloudsql_client
  id = "seoul-transit-prod roles/cloudsql.client serviceAccount:transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_project_iam_member.warehouse_cloudsql_client
  id = "seoul-transit-prod roles/cloudsql.client serviceAccount:transit-warehouse-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_project_iam_member.workflow_cloudsql_editor
  id = "seoul-transit-prod roles/cloudsql.editor serviceAccount:transit-workflow-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_project_iam_member.github_deployer_firebasehosting_admin
  id = "seoul-transit-prod roles/firebasehosting.admin serviceAccount:github-deployer@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_project_iam_member.workflow_logging_logWriter
  id = "seoul-transit-prod roles/logging.logWriter serviceAccount:transit-workflow-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_project_iam_member.github_deployer_run_developer
  id = "seoul-transit-prod roles/run.developer serviceAccount:github-deployer@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_project_iam_member.workflow_run_developer
  id = "seoul-transit-prod roles/run.developer serviceAccount:transit-workflow-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_project_iam_member.github_deployer_serviceusage_serviceUsageConsumer
  id = "seoul-transit-prod roles/serviceusage.serviceUsageConsumer serviceAccount:github-deployer@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_project_iam_member.workflow_workflows_invoker
  id = "seoul-transit-prod roles/workflows.invoker serviceAccount:transit-workflow-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_service_account_iam_member.api_iam_serviceAccountUser_by_github_deployer
  id = "projects/seoul-transit-prod/serviceAccounts/transit-api-sa@seoul-transit-prod.iam.gserviceaccount.com roles/iam.serviceAccountUser serviceAccount:github-deployer@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_service_account_iam_member.collector_iam_serviceAccountUser_by_workflow
  id = "projects/seoul-transit-prod/serviceAccounts/transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com roles/iam.serviceAccountUser serviceAccount:transit-workflow-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_service_account_iam_member.warehouse_iam_serviceAccountUser_by_workflow
  id = "projects/seoul-transit-prod/serviceAccounts/transit-warehouse-sa@seoul-transit-prod.iam.gserviceaccount.com roles/iam.serviceAccountUser serviceAccount:transit-workflow-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_service_account_iam_member.github_deployer_iam_workloadIdentityUser_by_github_repo
  id = "projects/seoul-transit-prod/serviceAccounts/github-deployer@seoul-transit-prod.iam.gserviceaccount.com roles/iam.workloadIdentityUser principalSet://iam.googleapis.com/projects/183095150881/locations/global/workloadIdentityPools/github/attribute.repository/Ianx2933/SeoulTransitPlatform"
}

import {
  to = google_secret_manager_secret_iam_member.db_password_api
  id = "projects/seoul-transit-prod/secrets/db-password roles/secretmanager.secretAccessor serviceAccount:transit-api-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_secret_manager_secret_iam_member.db_password_warehouse
  id = "projects/seoul-transit-prod/secrets/db-password roles/secretmanager.secretAccessor serviceAccount:transit-warehouse-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_secret_manager_secret_iam_member.pipeline_db_url_collector
  id = "projects/seoul-transit-prod/secrets/pipeline-db-url roles/secretmanager.secretAccessor serviceAccount:transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_secret_manager_secret_iam_member.seoul_bus_api_key_api
  id = "projects/seoul-transit-prod/secrets/seoul-bus-api-key roles/secretmanager.secretAccessor serviceAccount:transit-api-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_secret_manager_secret_iam_member.seoul_bus_api_key_collector
  id = "projects/seoul-transit-prod/secrets/seoul-bus-api-key roles/secretmanager.secretAccessor serviceAccount:transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_secret_manager_secret_iam_member.seoul_hourly_api_key_collector
  id = "projects/seoul-transit-prod/secrets/seoul-hourly-api-key roles/secretmanager.secretAccessor serviceAccount:transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_storage_bucket_iam_member.open_data_warehouse_storage_objectAdmin
  id = "b/seoul-transit-open-data roles/storage.objectAdmin serviceAccount:transit-warehouse-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_storage_bucket_iam_member.open_data_public_storage_objectViewer
  id = "b/seoul-transit-open-data roles/storage.objectViewer allUsers"
}

import {
  to = google_storage_bucket_iam_member.prod_archive_cloudsql_storage_objectCreator
  id = "b/seoul-transit-prod-archive roles/storage.objectCreator serviceAccount:p183095150881-i4vp3d@gcp-sa-cloud-sql.iam.gserviceaccount.com"
}

import {
  to = google_storage_bucket_iam_member.prod_pg_backups_cloudsql_storage_legacyBucketReader
  id = "b/seoul-transit-prod-pg-backups roles/storage.legacyBucketReader serviceAccount:p183095150881-i4vp3d@gcp-sa-cloud-sql.iam.gserviceaccount.com"
}

import {
  to = google_storage_bucket_iam_member.prod_pg_backups_cloudsql_storage_objectAdmin
  id = "b/seoul-transit-prod-pg-backups roles/storage.objectAdmin serviceAccount:p183095150881-i4vp3d@gcp-sa-cloud-sql.iam.gserviceaccount.com"
}

import {
  to = google_storage_bucket_iam_member.prod_pg_backups_cloudsql_storage_objectViewer
  id = "b/seoul-transit-prod-pg-backups roles/storage.objectViewer serviceAccount:p183095150881-i4vp3d@gcp-sa-cloud-sql.iam.gserviceaccount.com"
}

import {
  to = google_storage_bucket_iam_member.prod_pg_backups_workflow_storage_objectViewer
  id = "b/seoul-transit-prod-pg-backups roles/storage.objectViewer serviceAccount:transit-workflow-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_storage_bucket_iam_member.prod_pipeline_collector_storage_objectAdmin
  id = "b/seoul-transit-prod-pipeline roles/storage.objectAdmin serviceAccount:transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_storage_bucket_iam_member.prod_pipeline_collector_storage_objectCreator
  id = "b/seoul-transit-prod-pipeline roles/storage.objectCreator serviceAccount:transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_storage_bucket_iam_member.prod_pipeline_warehouse_storage_objectUser
  id = "b/seoul-transit-prod-pipeline roles/storage.objectUser serviceAccount:transit-warehouse-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_storage_bucket_iam_member.prod_pipeline_cloudsql_storage_objectViewer
  id = "b/seoul-transit-prod-pipeline roles/storage.objectViewer serviceAccount:p183095150881-i4vp3d@gcp-sa-cloud-sql.iam.gserviceaccount.com"
}

import {
  to = google_storage_bucket_iam_member.prod_pipeline_warehouse_storage_objectViewer
  id = "b/seoul-transit-prod-pipeline roles/storage.objectViewer serviceAccount:transit-warehouse-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_storage_bucket_iam_member.prod_pipeline_workflow_storage_objectViewer
  id = "b/seoul-transit-prod-pipeline roles/storage.objectViewer serviceAccount:transit-workflow-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_cloud_run_v2_service_iam_member.api_invoker_public
  id = "projects/seoul-transit-prod/locations/asia-northeast3/services/transit-api roles/run.invoker allUsers"
}

import {
  to = google_cloud_run_v2_service_iam_member.prediction_invoker_api
  id = "projects/seoul-transit-prod/locations/asia-northeast3/services/transit-prediction roles/run.invoker serviceAccount:transit-api-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

import {
  to = google_cloud_run_v2_job_iam_member.collector_invoker_scheduler
  id = "projects/seoul-transit-prod/locations/asia-northeast3/jobs/transit-collector roles/run.invoker serviceAccount:transit-scheduler-sa@seoul-transit-prod.iam.gserviceaccount.com"
}

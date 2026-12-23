# Access granted to the platform's own identities. Additive members only: each
# resource adds one role for one member and never rewrites a whole policy, so roles
# granted by Google or by hand elsewhere are left alone.
#
# Not managed here: Google's service agents, the project owner, Firebase's own
# account, the buckets' legacy project roles, and the default compute account's
# grants (see CHANGES_r17_iam.md).

resource "google_project_iam_member" "github_deployer_artifactregistry_writer" {
  project = "seoul-transit-prod"
  role    = "roles/artifactregistry.writer"
  member  = google_service_account.github_deployer.member
}

resource "google_project_iam_member" "api_cloudsql_client" {
  project = "seoul-transit-prod"
  role    = "roles/cloudsql.client"
  member  = google_service_account.api_sa.member
}

resource "google_project_iam_member" "collector_cloudsql_client" {
  project = "seoul-transit-prod"
  role    = "roles/cloudsql.client"
  member  = google_service_account.collector_sa.member
}

resource "google_project_iam_member" "warehouse_cloudsql_client" {
  project = "seoul-transit-prod"
  role    = "roles/cloudsql.client"
  member  = google_service_account.warehouse_sa.member
}

resource "google_project_iam_member" "workflow_cloudsql_editor" {
  project = "seoul-transit-prod"
  role    = "roles/cloudsql.editor"
  member  = google_service_account.workflow_sa.member
}

resource "google_project_iam_member" "github_deployer_firebasehosting_admin" {
  project = "seoul-transit-prod"
  role    = "roles/firebasehosting.admin"
  member  = google_service_account.github_deployer.member
}

resource "google_project_iam_member" "workflow_logging_logWriter" {
  project = "seoul-transit-prod"
  role    = "roles/logging.logWriter"
  member  = google_service_account.workflow_sa.member
}

resource "google_project_iam_member" "github_deployer_run_developer" {
  project = "seoul-transit-prod"
  role    = "roles/run.developer"
  member  = google_service_account.github_deployer.member
}

resource "google_project_iam_member" "workflow_run_developer" {
  project = "seoul-transit-prod"
  role    = "roles/run.developer"
  member  = google_service_account.workflow_sa.member
}

resource "google_project_iam_member" "github_deployer_serviceusage_serviceUsageConsumer" {
  project = "seoul-transit-prod"
  role    = "roles/serviceusage.serviceUsageConsumer"
  member  = google_service_account.github_deployer.member
}

resource "google_project_iam_member" "workflow_workflows_invoker" {
  project = "seoul-transit-prod"
  role    = "roles/workflows.invoker"
  member  = google_service_account.workflow_sa.member
}

resource "google_service_account_iam_member" "api_iam_serviceAccountUser_by_github_deployer" {
  service_account_id = google_service_account.api_sa.name
  role               = "roles/iam.serviceAccountUser"
  member             = google_service_account.github_deployer.member
}

resource "google_service_account_iam_member" "collector_iam_serviceAccountUser_by_workflow" {
  service_account_id = google_service_account.collector_sa.name
  role               = "roles/iam.serviceAccountUser"
  member             = google_service_account.workflow_sa.member
}

resource "google_service_account_iam_member" "warehouse_iam_serviceAccountUser_by_workflow" {
  service_account_id = google_service_account.warehouse_sa.name
  role               = "roles/iam.serviceAccountUser"
  member             = google_service_account.workflow_sa.member
}

resource "google_service_account_iam_member" "github_deployer_iam_workloadIdentityUser_by_github_repo" {
  service_account_id = google_service_account.github_deployer.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.repository/Ianx2933/SeoulTransitPlatform"
}

resource "google_secret_manager_secret_iam_member" "db_password_api" {
  project   = "seoul-transit-prod"
  secret_id = google_secret_manager_secret.db_password.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = google_service_account.api_sa.member
}

resource "google_secret_manager_secret_iam_member" "db_password_warehouse" {
  project   = "seoul-transit-prod"
  secret_id = google_secret_manager_secret.db_password.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = google_service_account.warehouse_sa.member
}

resource "google_secret_manager_secret_iam_member" "pipeline_db_url_collector" {
  project   = "seoul-transit-prod"
  secret_id = google_secret_manager_secret.pipeline_db_url.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = google_service_account.collector_sa.member
}

resource "google_secret_manager_secret_iam_member" "seoul_bus_api_key_api" {
  project   = "seoul-transit-prod"
  secret_id = google_secret_manager_secret.seoul_bus_api_key.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = google_service_account.api_sa.member
}

resource "google_secret_manager_secret_iam_member" "seoul_bus_api_key_collector" {
  project   = "seoul-transit-prod"
  secret_id = google_secret_manager_secret.seoul_bus_api_key.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = google_service_account.collector_sa.member
}

resource "google_secret_manager_secret_iam_member" "seoul_hourly_api_key_collector" {
  project   = "seoul-transit-prod"
  secret_id = google_secret_manager_secret.seoul_hourly_api_key.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = google_service_account.collector_sa.member
}

resource "google_storage_bucket_iam_member" "open_data_warehouse_storage_objectAdmin" {
  bucket = google_storage_bucket.seoul_open_data.name
  role   = "roles/storage.objectAdmin"
  member = google_service_account.warehouse_sa.member
}

resource "google_storage_bucket_iam_member" "open_data_public_storage_objectViewer" {
  bucket = google_storage_bucket.seoul_open_data.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}

resource "google_storage_bucket_iam_member" "prod_archive_cloudsql_storage_objectCreator" {
  bucket = google_storage_bucket.seoul_prod_archive.name
  role   = "roles/storage.objectCreator"
  member = "serviceAccount:${google_sql_database_instance.db.service_account_email_address}"
}

resource "google_storage_bucket_iam_member" "prod_pg_backups_cloudsql_storage_legacyBucketReader" {
  bucket = google_storage_bucket.seoul_prod_pg_backups.name
  role   = "roles/storage.legacyBucketReader"
  member = "serviceAccount:${google_sql_database_instance.db.service_account_email_address}"
}

resource "google_storage_bucket_iam_member" "prod_pg_backups_cloudsql_storage_objectAdmin" {
  bucket = google_storage_bucket.seoul_prod_pg_backups.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_sql_database_instance.db.service_account_email_address}"
}

resource "google_storage_bucket_iam_member" "prod_pg_backups_cloudsql_storage_objectViewer" {
  bucket = google_storage_bucket.seoul_prod_pg_backups.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_sql_database_instance.db.service_account_email_address}"
}

resource "google_storage_bucket_iam_member" "prod_pg_backups_workflow_storage_objectViewer" {
  bucket = google_storage_bucket.seoul_prod_pg_backups.name
  role   = "roles/storage.objectViewer"
  member = google_service_account.workflow_sa.member
}

resource "google_storage_bucket_iam_member" "prod_pipeline_collector_storage_objectAdmin" {
  bucket = google_storage_bucket.seoul_prod_pipeline.name
  role   = "roles/storage.objectAdmin"
  member = google_service_account.collector_sa.member
}

resource "google_storage_bucket_iam_member" "prod_pipeline_collector_storage_objectCreator" {
  bucket = google_storage_bucket.seoul_prod_pipeline.name
  role   = "roles/storage.objectCreator"
  member = google_service_account.collector_sa.member
}

resource "google_storage_bucket_iam_member" "prod_pipeline_warehouse_storage_objectUser" {
  bucket = google_storage_bucket.seoul_prod_pipeline.name
  role   = "roles/storage.objectUser"
  member = google_service_account.warehouse_sa.member
}

resource "google_storage_bucket_iam_member" "prod_pipeline_cloudsql_storage_objectViewer" {
  bucket = google_storage_bucket.seoul_prod_pipeline.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_sql_database_instance.db.service_account_email_address}"
}

resource "google_storage_bucket_iam_member" "prod_pipeline_warehouse_storage_objectViewer" {
  bucket = google_storage_bucket.seoul_prod_pipeline.name
  role   = "roles/storage.objectViewer"
  member = google_service_account.warehouse_sa.member
}

resource "google_storage_bucket_iam_member" "prod_pipeline_workflow_storage_objectViewer" {
  bucket = google_storage_bucket.seoul_prod_pipeline.name
  role   = "roles/storage.objectViewer"
  member = google_service_account.workflow_sa.member
}

resource "google_cloud_run_v2_service_iam_member" "api_invoker_public" {
  project  = "seoul-transit-prod"
  location = "asia-northeast3"
  name     = google_cloud_run_v2_service.api.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

resource "google_cloud_run_v2_service_iam_member" "prediction_invoker_api" {
  project  = "seoul-transit-prod"
  location = "asia-northeast3"
  name     = google_cloud_run_v2_service.prediction.name
  role     = "roles/run.invoker"
  member   = google_service_account.api_sa.member
}

resource "google_cloud_run_v2_job_iam_member" "collector_invoker_scheduler" {
  project  = "seoul-transit-prod"
  location = "asia-northeast3"
  name     = google_cloud_run_v2_job.collector.name
  role     = "roles/run.invoker"
  member   = google_service_account.scheduler_sa.member
}

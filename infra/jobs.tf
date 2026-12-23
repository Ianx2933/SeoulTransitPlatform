resource "google_cloud_run_v2_job" "bus_route_path" {
  annotations           = {}
  client                = "gcloud"
  client_version        = "583.0.0"
  deletion_policy       = "DELETE"
  deletion_protection   = true
  labels                = {}
  launch_stage          = "GA"
  location              = "asia-northeast3"
  name                  = "transit-bus-route-path"
  project               = "seoul-transit-prod"
  run_execution_token   = null
  start_execution_token = null
  tags                  = null
  template {
    annotations = {}
    labels      = {}
    parallelism = 0
    task_count  = 1
    template {
      encryption_key                = null
      execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
      gpu_zonal_redundancy_disabled = false
      max_retries                   = 0
      service_account               = "transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
      timeout                       = "1800s"
      containers {
        args        = ["-m", "pipelines.bus_route_path.load_bus_route_path", "--max-calls", "900", "--stale-days", "30"]
        command     = ["python"]
        depends_on  = []
        image       = "asia-northeast3-docker.pkg.dev/seoul-transit-prod/app/transit-collector:62f1648"
        name        = null
        working_dir = null
        env {
          name  = "PIPELINE_DB_URL"
          value = null
          value_source {
            secret_key_ref {
              secret  = "pipeline-db-url"
              version = "latest"
            }
          }
        }
        env {
          name  = "SEOUL_BUS_API_KEY"
          value = null
          value_source {
            secret_key_ref {
              secret  = "seoul-bus-api-key"
              version = "latest"
            }
          }
        }
        resources {
          limits = {
            cpu    = "1000m"
            memory = "1Gi"
          }
        }
        volume_mounts {
          mount_path = "/cloudsql"
          name       = "cloudsql"
          sub_path   = null
        }
      }
      volumes {
        name = "cloudsql"
        cloud_sql_instance {
          instances = ["seoul-transit-prod:asia-northeast3:transit-db"]
        }
      }
    }
  }

  lifecycle {
    # Images are built and rolled out outside Terraform.
    ignore_changes = [client, client_version, template[0].template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_job" "collector" {
  annotations           = {}
  client                = "gcloud"
  client_version        = "583.0.0"
  deletion_policy       = "DELETE"
  deletion_protection   = true
  labels                = {}
  launch_stage          = "GA"
  location              = "asia-northeast3"
  name                  = "transit-collector"
  project               = "seoul-transit-prod"
  run_execution_token   = null
  start_execution_token = null
  tags                  = null
  template {
    annotations = {}
    labels      = {}
    parallelism = 0
    task_count  = 1
    template {
      encryption_key                = null
      execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
      gpu_zonal_redundancy_disabled = false
      max_retries                   = 1
      service_account               = "transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
      timeout                       = "7200s"
      containers {
        args        = []
        command     = []
        depends_on  = []
        image       = "asia-northeast3-docker.pkg.dev/seoul-transit-prod/app/transit-collector:c862b57"
        name        = null
        working_dir = null
        env {
          name  = "PIPELINE_DB_URL"
          value = null
          value_source {
            secret_key_ref {
              secret  = "pipeline-db-url"
              version = "latest"
            }
          }
        }
        env {
          name  = "SEOUL_API_KEY"
          value = null
          value_source {
            secret_key_ref {
              secret  = "seoul-hourly-api-key"
              version = "latest"
            }
          }
        }
        resources {
          limits = {
            cpu    = "1000m"
            memory = "1Gi"
          }
        }
        volume_mounts {
          mount_path = "/cloudsql"
          name       = "cloudsql"
          sub_path   = null
        }
      }
      volumes {
        name = "cloudsql"
        cloud_sql_instance {
          instances = ["seoul-transit-prod:asia-northeast3:transit-db"]
        }
      }
    }
  }

  lifecycle {
    # Images are built and rolled out outside Terraform.
    ignore_changes = [client, client_version, template[0].template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_job" "dow_ratio" {
  annotations           = {}
  client                = "gcloud"
  client_version        = "583.0.0"
  deletion_policy       = "DELETE"
  deletion_protection   = true
  labels                = {}
  launch_stage          = "GA"
  location              = "asia-northeast3"
  name                  = "transit-dow-ratio"
  project               = "seoul-transit-prod"
  run_execution_token   = null
  start_execution_token = null
  tags                  = null
  template {
    annotations = {}
    labels      = {}
    parallelism = 0
    task_count  = 1
    template {
      encryption_key                = null
      execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
      gpu_zonal_redundancy_disabled = false
      max_retries                   = 0
      service_account               = "transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
      timeout                       = "21600s"
      containers {
        args        = ["-m", "pipelines.hourly_od_estimation.solve_dow_hourly_ratio", "--min-months", "3", "--route-batch", "25"]
        command     = ["python"]
        depends_on  = []
        image       = "asia-northeast3-docker.pkg.dev/seoul-transit-prod/app/transit-collector:c862b57"
        name        = null
        working_dir = null
        env {
          name  = "PIPELINE_DB_URL"
          value = null
          value_source {
            secret_key_ref {
              secret  = "pipeline-db-url"
              version = "latest"
            }
          }
        }
        resources {
          limits = {
            cpu    = "2"
            memory = "8Gi"
          }
        }
        volume_mounts {
          mount_path = "/cloudsql"
          name       = "cloudsql"
          sub_path   = null
        }
      }
      volumes {
        name = "cloudsql"
        cloud_sql_instance {
          instances = ["seoul-transit-prod:asia-northeast3:transit-db"]
        }
      }
    }
  }

  lifecycle {
    # Images are built and rolled out outside Terraform.
    ignore_changes = [client, client_version, template[0].template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_job" "estimate_od" {
  annotations           = {}
  client                = "gcloud"
  client_version        = "583.0.0"
  deletion_policy       = "DELETE"
  deletion_protection   = true
  labels                = {}
  launch_stage          = "GA"
  location              = "asia-northeast3"
  name                  = "transit-estimate-od"
  project               = "seoul-transit-prod"
  run_execution_token   = null
  start_execution_token = null
  tags                  = null
  template {
    annotations = {}
    labels      = {}
    parallelism = 0
    task_count  = 1
    template {
      encryption_key                = null
      execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
      gpu_zonal_redundancy_disabled = false
      max_retries                   = 0
      service_account               = "transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
      timeout                       = "10800s"
      containers {
        args        = ["-m", "pipelines.hourly_od_estimation.estimate_hourly_od", "--source", "typical", "--day-types", "weekday", "--replace"]
        command     = ["python"]
        depends_on  = []
        image       = "asia-northeast3-docker.pkg.dev/seoul-transit-prod/app/transit-collector:d5d59d6"
        name        = null
        working_dir = null
        env {
          name  = "PIPELINE_DB_URL"
          value = null
          value_source {
            secret_key_ref {
              secret  = "pipeline-db-url"
              version = "latest"
            }
          }
        }
        resources {
          limits = {
            cpu    = "2"
            memory = "4Gi"
          }
        }
        volume_mounts {
          mount_path = "/cloudsql"
          name       = "cloudsql"
          sub_path   = null
        }
      }
      volumes {
        name = "cloudsql"
        cloud_sql_instance {
          instances = ["seoul-transit-prod:asia-northeast3:transit-db"]
        }
      }
    }
  }

  lifecycle {
    # Images are built and rolled out outside Terraform.
    ignore_changes = [client, client_version, template[0].template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_job" "integrated_light" {
  annotations           = {}
  client                = "gcloud"
  client_version        = "583.0.0"
  deletion_policy       = "DELETE"
  deletion_protection   = true
  labels                = {}
  launch_stage          = "GA"
  location              = "asia-northeast3"
  name                  = "transit-integrated-light"
  project               = "seoul-transit-prod"
  run_execution_token   = null
  start_execution_token = null
  tags                  = null
  template {
    annotations = {}
    labels      = {}
    parallelism = 0
    task_count  = 1
    template {
      encryption_key                = null
      execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
      gpu_zonal_redundancy_disabled = false
      max_retries                   = 1
      service_account               = "transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
      timeout                       = "7200s"
      containers {
        args        = ["pipelines/subway_integration_light/build_integrated_hourly_transit_demand_light.py"]
        command     = ["python"]
        depends_on  = []
        image       = "asia-northeast3-docker.pkg.dev/seoul-transit-prod/app/transit-collector:c862b57"
        name        = null
        working_dir = null
        env {
          name  = "PIPELINE_DB_URL"
          value = null
          value_source {
            secret_key_ref {
              secret  = "pipeline-db-url"
              version = "latest"
            }
          }
        }
        resources {
          limits = {
            cpu    = "2"
            memory = "8Gi"
          }
        }
        volume_mounts {
          mount_path = "/cloudsql"
          name       = "cloudsql"
          sub_path   = null
        }
      }
      volumes {
        name = "cloudsql"
        cloud_sql_instance {
          instances = ["seoul-transit-prod:asia-northeast3:transit-db"]
        }
      }
    }
  }

  lifecycle {
    # Images are built and rolled out outside Terraform.
    ignore_changes = [client, client_version, template[0].template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_job" "month_day_count" {
  annotations           = {}
  client                = "gcloud"
  client_version        = "583.0.0"
  deletion_policy       = "DELETE"
  deletion_protection   = true
  labels                = {}
  launch_stage          = "GA"
  location              = "asia-northeast3"
  name                  = "transit-month-day-count"
  project               = "seoul-transit-prod"
  run_execution_token   = null
  start_execution_token = null
  tags                  = null
  template {
    annotations = {}
    labels      = {}
    parallelism = 0
    task_count  = 1
    template {
      encryption_key                = null
      execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
      gpu_zonal_redundancy_disabled = false
      max_retries                   = 0
      service_account               = "transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
      timeout                       = "600s"
      containers {
        args        = ["-m", "pipelines.hourly_od_estimation.build_month_day_count"]
        command     = ["python"]
        depends_on  = []
        image       = "asia-northeast3-docker.pkg.dev/seoul-transit-prod/app/transit-collector:c862b57"
        name        = null
        working_dir = null
        env {
          name  = "PIPELINE_DB_URL"
          value = null
          value_source {
            secret_key_ref {
              secret  = "pipeline-db-url"
              version = "latest"
            }
          }
        }
        resources {
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }
        volume_mounts {
          mount_path = "/cloudsql"
          name       = "cloudsql"
          sub_path   = null
        }
      }
      volumes {
        name = "cloudsql"
        cloud_sql_instance {
          instances = ["seoul-transit-prod:asia-northeast3:transit-db"]
        }
      }
    }
  }

  lifecycle {
    # Images are built and rolled out outside Terraform.
    ignore_changes = [client, client_version, template[0].template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_job" "od_collect" {
  annotations           = {}
  client                = "gcloud"
  client_version        = "583.0.0"
  deletion_policy       = "DELETE"
  deletion_protection   = true
  labels                = {}
  launch_stage          = "GA"
  location              = "asia-northeast3"
  name                  = "transit-od-collect"
  project               = "seoul-transit-prod"
  run_execution_token   = null
  start_execution_token = null
  tags                  = null
  template {
    annotations = {}
    labels      = {}
    parallelism = 0
    task_count  = 1
    template {
      encryption_key                = null
      execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
      gpu_zonal_redundancy_disabled = false
      max_retries                   = 0
      service_account               = "transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
      timeout                       = "3600s"
      containers {
        args        = ["-m", "pipelines.od_stacking.collect_topis_od"]
        command     = ["python"]
        depends_on  = []
        image       = "asia-northeast3-docker.pkg.dev/seoul-transit-prod/app/transit-collector:c862b57"
        name        = null
        working_dir = null
        env {
          name  = "OD_RAW_URI"
          value = "gs://seoul-transit-prod-pipeline/od-raw"
        }
        resources {
          limits = {
            cpu    = "1"
            memory = "1Gi"
          }
        }
      }
    }
  }

  lifecycle {
    # Images are built and rolled out outside Terraform.
    ignore_changes = [client, client_version, template[0].template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_job" "od_correct" {
  annotations           = {}
  client                = "gcloud"
  client_version        = "583.0.0"
  deletion_policy       = "DELETE"
  deletion_protection   = true
  labels                = {}
  launch_stage          = "GA"
  location              = "asia-northeast3"
  name                  = "transit-od-correct"
  project               = "seoul-transit-prod"
  run_execution_token   = null
  start_execution_token = null
  tags                  = null
  template {
    annotations = {}
    labels      = {}
    parallelism = 10
    task_count  = 10
    template {
      encryption_key                = null
      execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
      gpu_zonal_redundancy_disabled = false
      max_retries                   = 0
      service_account               = "transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
      timeout                       = "3600s"
      containers {
        args        = ["pipelines/od_correction/src/od_correct_job.py"]
        command     = ["python"]
        depends_on  = []
        image       = "asia-northeast3-docker.pkg.dev/seoul-transit-prod/app/transit-collector:c862b57"
        name        = null
        working_dir = null
        env {
          name  = "OD_CORRECT_IMAGE"
          value = "transit-collector:4d43178"
        }
        env {
          name  = "OD_CURATED_URI"
          value = "gs://seoul-transit-prod-pipeline/od-curated"
        }
        env {
          name  = "OD_RAW_URI"
          value = "gs://seoul-transit-prod-pipeline/od-raw"
        }
        env {
          name  = "OD_REFERENCE_URI"
          value = "gs://seoul-transit-prod-pipeline/reference/od_reference_251014.csv"
        }
        env {
          name  = "PIPELINE_DB_URL"
          value = null
          value_source {
            secret_key_ref {
              secret  = "pipeline-db-url"
              version = "latest"
            }
          }
        }
        resources {
          limits = {
            cpu    = "1"
            memory = "4Gi"
          }
        }
        volume_mounts {
          mount_path = "/cloudsql"
          name       = "cloudsql"
          sub_path   = null
        }
      }
      volumes {
        name = "cloudsql"
        cloud_sql_instance {
          instances = ["seoul-transit-prod:asia-northeast3:transit-db"]
        }
      }
    }
  }

  lifecycle {
    # Images are built and rolled out outside Terraform.
    ignore_changes = [client, client_version, template[0].template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_job" "od_dong_load" {
  annotations           = {}
  client                = "gcloud"
  client_version        = "583.0.0"
  deletion_policy       = "DELETE"
  deletion_protection   = true
  labels                = {}
  launch_stage          = "GA"
  location              = "asia-northeast3"
  name                  = "transit-od-dong-load"
  project               = "seoul-transit-prod"
  run_execution_token   = null
  start_execution_token = null
  tags                  = null
  template {
    annotations = {}
    labels      = {}
    parallelism = 0
    task_count  = 1
    template {
      encryption_key                = null
      execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
      gpu_zonal_redundancy_disabled = false
      max_retries                   = 0
      service_account               = "transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
      timeout                       = "1800s"
      containers {
        args        = ["-m", "pipelines.od_dong.load_od_dong"]
        command     = ["python"]
        depends_on  = []
        image       = "asia-northeast3-docker.pkg.dev/seoul-transit-prod/app/transit-collector:48beea5"
        name        = null
        working_dir = null
        env {
          name  = "PIPELINE_DB_URL"
          value = null
          value_source {
            secret_key_ref {
              secret  = "pipeline-db-url"
              version = "latest"
            }
          }
        }
        resources {
          limits = {
            cpu    = "1000m"
            memory = "2Gi"
          }
        }
        volume_mounts {
          mount_path = "/cloudsql"
          name       = "cloudsql"
          sub_path   = null
        }
      }
      volumes {
        name = "cloudsql"
        cloud_sql_instance {
          instances = ["seoul-transit-prod:asia-northeast3:transit-db"]
        }
      }
    }
  }

  lifecycle {
    # Images are built and rolled out outside Terraform.
    ignore_changes = [client, client_version, template[0].template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_job" "od_typical_load" {
  annotations           = {}
  client                = "gcloud"
  client_version        = "583.0.0"
  deletion_policy       = "DELETE"
  deletion_protection   = true
  labels                = {}
  launch_stage          = "GA"
  location              = "asia-northeast3"
  name                  = "transit-od-typical-load"
  project               = "seoul-transit-prod"
  run_execution_token   = null
  start_execution_token = null
  tags                  = null
  template {
    annotations = {}
    labels      = {}
    parallelism = 0
    task_count  = 1
    template {
      encryption_key                = null
      execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
      gpu_zonal_redundancy_disabled = false
      max_retries                   = 0
      service_account               = "transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
      timeout                       = "3600s"
      containers {
        args        = ["-m", "pipelines.od_typical.load_typical_od", "--day-types", "weekday,saturday,sunday_holiday"]
        command     = ["python"]
        depends_on  = []
        image       = "asia-northeast3-docker.pkg.dev/seoul-transit-prod/app/transit-collector:c862b57"
        name        = null
        working_dir = null
        env {
          name  = "PIPELINE_DB_URL"
          value = null
          value_source {
            secret_key_ref {
              secret  = "pipeline-db-url"
              version = "latest"
            }
          }
        }
        resources {
          limits = {
            cpu    = "1"
            memory = "4Gi"
          }
        }
        volume_mounts {
          mount_path = "/cloudsql"
          name       = "cloudsql"
          sub_path   = null
        }
      }
      volumes {
        name = "cloudsql"
        cloud_sql_instance {
          instances = ["seoul-transit-prod:asia-northeast3:transit-db"]
        }
      }
    }
  }

  lifecycle {
    # Images are built and rolled out outside Terraform.
    ignore_changes = [client, client_version, template[0].template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_job" "publish" {
  annotations           = {}
  client                = "gcloud"
  client_version        = "583.0.0"
  deletion_policy       = "DELETE"
  deletion_protection   = true
  labels                = {}
  launch_stage          = "GA"
  location              = "asia-northeast3"
  name                  = "transit-publish"
  project               = "seoul-transit-prod"
  run_execution_token   = null
  start_execution_token = null
  tags                  = null
  template {
    annotations = {}
    labels      = {}
    parallelism = 0
    task_count  = 1
    template {
      encryption_key                = null
      execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
      gpu_zonal_redundancy_disabled = false
      max_retries                   = 0
      service_account               = "transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
      timeout                       = "1800s"
      containers {
        args        = ["-m", "pipelines.hourly_od_estimation.publish_rebuild"]
        command     = ["python"]
        depends_on  = []
        image       = "asia-northeast3-docker.pkg.dev/seoul-transit-prod/app/transit-collector:c862b57"
        name        = null
        working_dir = null
        env {
          name  = "PIPELINE_DB_URL"
          value = null
          value_source {
            secret_key_ref {
              secret  = "pipeline-db-url"
              version = "latest"
            }
          }
        }
        resources {
          limits = {
            cpu    = "1000m"
            memory = "1Gi"
          }
        }
        volume_mounts {
          mount_path = "/cloudsql"
          name       = "cloudsql"
          sub_path   = null
        }
      }
      volumes {
        name = "cloudsql"
        cloud_sql_instance {
          instances = ["seoul-transit-prod:asia-northeast3:transit-db"]
        }
      }
    }
  }

  lifecycle {
    # Images are built and rolled out outside Terraform.
    ignore_changes = [client, client_version, template[0].template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_job" "stop_demand" {
  annotations           = {}
  client                = "gcloud"
  client_version        = "583.0.0"
  deletion_policy       = "DELETE"
  deletion_protection   = true
  labels                = {}
  launch_stage          = "GA"
  location              = "asia-northeast3"
  name                  = "transit-stop-demand"
  project               = "seoul-transit-prod"
  run_execution_token   = null
  start_execution_token = null
  tags                  = null
  template {
    annotations = {}
    labels      = {}
    parallelism = 0
    task_count  = 1
    template {
      encryption_key                = null
      execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
      gpu_zonal_redundancy_disabled = false
      max_retries                   = 1
      service_account               = "transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
      timeout                       = "7200s"
      containers {
        args        = ["pipelines/hourly_stop_pattern/estimate_hourly_stop_demand.py"]
        command     = ["python"]
        depends_on  = []
        image       = "asia-northeast3-docker.pkg.dev/seoul-transit-prod/app/transit-collector:c862b57"
        name        = null
        working_dir = null
        env {
          name  = "PIPELINE_DB_URL"
          value = null
          value_source {
            secret_key_ref {
              secret  = "pipeline-db-url"
              version = "latest"
            }
          }
        }
        resources {
          limits = {
            cpu    = "2"
            memory = "8Gi"
          }
        }
        volume_mounts {
          mount_path = "/cloudsql"
          name       = "cloudsql"
          sub_path   = null
        }
      }
      volumes {
        name = "cloudsql"
        cloud_sql_instance {
          instances = ["seoul-transit-prod:asia-northeast3:transit-db"]
        }
      }
    }
  }

  lifecycle {
    # Images are built and rolled out outside Terraform.
    ignore_changes = [client, client_version, template[0].template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_job" "stop_pattern" {
  annotations           = {}
  client                = "gcloud"
  client_version        = "583.0.0"
  deletion_policy       = "DELETE"
  deletion_protection   = true
  labels                = {}
  launch_stage          = "GA"
  location              = "asia-northeast3"
  name                  = "transit-stop-pattern"
  project               = "seoul-transit-prod"
  run_execution_token   = null
  start_execution_token = null
  tags                  = null
  template {
    annotations = {}
    labels      = {}
    parallelism = 0
    task_count  = 1
    template {
      encryption_key                = null
      execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
      gpu_zonal_redundancy_disabled = false
      max_retries                   = 0
      service_account               = "transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
      timeout                       = "21600s"
      containers {
        args        = ["pipelines/hourly_stop_pattern/solve_dow_hourly_stop_pattern.py", "--min-months", "4", "--route-batch", "25"]
        command     = ["python"]
        depends_on  = []
        image       = "asia-northeast3-docker.pkg.dev/seoul-transit-prod/app/transit-collector:c862b57"
        name        = null
        working_dir = null
        env {
          name  = "PIPELINE_DB_URL"
          value = null
          value_source {
            secret_key_ref {
              secret  = "pipeline-db-url"
              version = "latest"
            }
          }
        }
        resources {
          limits = {
            cpu    = "2"
            memory = "8Gi"
          }
        }
        volume_mounts {
          mount_path = "/cloudsql"
          name       = "cloudsql"
          sub_path   = null
        }
      }
      volumes {
        name = "cloudsql"
        cloud_sql_instance {
          instances = ["seoul-transit-prod:asia-northeast3:transit-db"]
        }
      }
    }
  }

  lifecycle {
    # Images are built and rolled out outside Terraform.
    ignore_changes = [client, client_version, template[0].template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_job" "validate" {
  annotations           = {}
  client                = "gcloud"
  client_version        = "583.0.0"
  deletion_policy       = "DELETE"
  deletion_protection   = true
  labels                = {}
  launch_stage          = "GA"
  location              = "asia-northeast3"
  name                  = "transit-validate"
  project               = "seoul-transit-prod"
  run_execution_token   = null
  start_execution_token = null
  tags                  = null
  template {
    annotations = {}
    labels      = {}
    parallelism = 0
    task_count  = 1
    template {
      encryption_key                = null
      execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
      gpu_zonal_redundancy_disabled = false
      max_retries                   = 0
      service_account               = "transit-collector-sa@seoul-transit-prod.iam.gserviceaccount.com"
      timeout                       = "10800s"
      containers {
        args        = ["-m", "pipelines.hourly_od_estimation.validate_rebuild", "--source", "typical", "--day-types", "weekday"]
        command     = ["python"]
        depends_on  = []
        image       = "asia-northeast3-docker.pkg.dev/seoul-transit-prod/app/transit-collector:c862b57"
        name        = null
        working_dir = null
        env {
          name  = "PIPELINE_DB_URL"
          value = null
          value_source {
            secret_key_ref {
              secret  = "pipeline-db-url"
              version = "latest"
            }
          }
        }
        resources {
          limits = {
            cpu    = "2"
            memory = "2Gi"
          }
        }
        volume_mounts {
          mount_path = "/cloudsql"
          name       = "cloudsql"
          sub_path   = null
        }
      }
      volumes {
        name = "cloudsql"
        cloud_sql_instance {
          instances = ["seoul-transit-prod:asia-northeast3:transit-db"]
        }
      }
    }
  }

  lifecycle {
    # Images are built and rolled out outside Terraform.
    ignore_changes = [client, client_version, template[0].template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_job" "warehouse" {
  annotations           = {}
  client                = "gcloud"
  client_version        = "583.0.0"
  deletion_policy       = "DELETE"
  deletion_protection   = true
  labels                = {}
  launch_stage          = "GA"
  location              = "asia-northeast3"
  name                  = "transit-warehouse"
  project               = "seoul-transit-prod"
  run_execution_token   = null
  start_execution_token = null
  tags                  = null
  template {
    annotations = {}
    labels      = {}
    parallelism = 0
    task_count  = 1
    template {
      encryption_key                = null
      execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
      gpu_zonal_redundancy_disabled = false
      max_retries                   = 0
      service_account               = "transit-warehouse-sa@seoul-transit-prod.iam.gserviceaccount.com"
      timeout                       = "7200s"
      containers {
        args        = []
        command     = []
        depends_on  = []
        image       = "asia-northeast3-docker.pkg.dev/seoul-transit-prod/app/transit-warehouse:90828e6"
        name        = null
        working_dir = null
        env {
          name  = "BQ_PROJECT"
          value = "project-9c77d932-f0d2-47bb-947"
        }
        env {
          name  = "CLOUD_SQL_INSTANCE"
          value = "seoul-transit-prod:asia-northeast3:transit-db"
        }
        env {
          name  = "PGPASSWORD"
          value = null
          value_source {
            secret_key_ref {
              secret  = "db-password"
              version = "latest"
            }
          }
        }
        resources {
          limits = {
            cpu    = "2"
            memory = "8Gi"
          }
        }
        volume_mounts {
          mount_path = "/cloudsql"
          name       = "cloudsql"
          sub_path   = null
        }
      }
      volumes {
        name = "cloudsql"
        cloud_sql_instance {
          instances = ["seoul-transit-prod:asia-northeast3:transit-db"]
        }
      }
    }
  }

  lifecycle {
    # Images are built and rolled out outside Terraform.
    ignore_changes = [client, client_version, template[0].template[0].containers[0].image]
  }
}

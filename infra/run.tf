resource "google_cloud_run_v2_service" "api" {
  annotations          = {}
  client               = "gcloud"
  client_version       = "595.0.0"
  custom_audiences     = []
  default_uri_disabled = false
  deletion_policy      = "DELETE"
  deletion_protection  = true
  description          = null
  iap_enabled          = false
  ingress              = "INGRESS_TRAFFIC_ALL"
  invoker_iam_disabled = false
  labels               = {}
  launch_stage         = "GA"
  location             = "asia-northeast3"
  name                 = "transit-api"
  project              = "seoul-transit-prod"
  tags                 = null
  scaling {
    manual_instance_count = 0
    max_instance_count    = 3
    min_instance_count    = 0
    scaling_mode          = null
  }
  template {
    annotations                   = {}
    encryption_key                = null
    execution_environment         = null
    gpu_zonal_redundancy_disabled = false
    health_check_disabled         = false
    labels = {
      key-rotated = "20261104"
    }
    max_instance_request_concurrency = 80
    revision                         = null
    service_account                  = "transit-api-sa@seoul-transit-prod.iam.gserviceaccount.com"
    session_affinity                 = false
    timeout                          = "300s"
    containers {
      args             = []
      base_image_uri   = null
      command          = []
      depends_on       = []
      image            = "asia-northeast3-docker.pkg.dev/seoul-transit-prod/app/transit-api:d839a84"
      name             = null
      sandbox_launcher = false
      working_dir      = null
      env {
        name  = "BQ_ENABLED"
        value = "true"
      }
      env {
        name  = "CACHE_TYPE"
        value = "caffeine"
      }
      env {
        name  = "DB_PASSWORD"
        value = null
        value_source {
          secret_key_ref {
            secret  = "db-password"
            version = "latest"
          }
        }
      }
      env {
        name  = "DB_POOL_MAX"
        value = "3"
      }
      env {
        name  = "DB_STATEMENT_TIMEOUT"
        value = "25s"
      }
      env {
        name  = "DB_URL"
        value = "jdbc:postgresql:///Seoul_Transit?cloudSqlInstance=seoul-transit-prod:asia-northeast3:transit-db&socketFactory=com.google.cloud.sql.postgres.SocketFactory"
      }
      env {
        name  = "DB_USERNAME"
        value = "postgres"
      }
      env {
        name  = "PREDICTION_SERVICE_AUTH_ENABLED"
        value = "true"
      }
      env {
        name  = "PREDICTION_SERVICE_BASE_URL"
        value = "https://transit-prediction-183095150881.asia-northeast3.run.app"
      }
      env {
        name  = "REDIS_HEALTH_ENABLED"
        value = "false"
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
      ports {
        container_port = 8080
        name           = "http1"
      }
      resources {
        cpu_idle = true
        limits = {
          cpu    = "1000m"
          memory = "1Gi"
        }
        startup_cpu_boost = true
      }
      startup_probe {
        failure_threshold     = 1
        initial_delay_seconds = 0
        period_seconds        = 240
        timeout_seconds       = 240
        tcp_socket {
          port = 8080
        }
      }
      volume_mounts {
        mount_path = "/cloudsql"
        name       = "cloudsql"
        sub_path   = null
      }
    }
    scaling {
      max_instance_count = 3
      min_instance_count = 1
    }
    volumes {
      name = "cloudsql"
      cloud_sql_instance {
        instances = ["seoul-transit-prod:asia-northeast3:transit-db"]
      }
    }
  }
  traffic {
    percent  = 100
    revision = null
    tag      = null
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
  }

  lifecycle {
    # GitHub Actions deploys new images; client fields change with every gcloud version.
    ignore_changes = [client, client_version, template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_service" "prediction" {
  annotations          = {}
  client               = "gcloud"
  client_version       = "583.0.0"
  custom_audiences     = []
  default_uri_disabled = false
  deletion_policy      = "DELETE"
  deletion_protection  = true
  description          = null
  iap_enabled          = false
  ingress              = "INGRESS_TRAFFIC_ALL"
  invoker_iam_disabled = false
  labels               = {}
  launch_stage         = "GA"
  location             = "asia-northeast3"
  name                 = "transit-prediction"
  project              = "seoul-transit-prod"
  tags                 = null
  scaling {
    manual_instance_count = 0
    max_instance_count    = 3
    min_instance_count    = 0
    scaling_mode          = null
  }
  template {
    annotations                      = {}
    encryption_key                   = null
    execution_environment            = null
    gpu_zonal_redundancy_disabled    = false
    health_check_disabled            = false
    labels                           = {}
    max_instance_request_concurrency = 80
    revision                         = null
    service_account                  = "transit-prediction-sa@seoul-transit-prod.iam.gserviceaccount.com"
    session_affinity                 = false
    timeout                          = "300s"
    containers {
      args             = []
      base_image_uri   = null
      command          = []
      depends_on       = []
      image            = "asia-northeast3-docker.pkg.dev/seoul-transit-prod/app/transit-prediction"
      name             = null
      sandbox_launcher = false
      working_dir      = null
      ports {
        container_port = 8080
        name           = "http1"
      }
      resources {
        cpu_idle = true
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
        startup_cpu_boost = true
      }
      startup_probe {
        failure_threshold     = 1
        initial_delay_seconds = 0
        period_seconds        = 240
        timeout_seconds       = 240
        tcp_socket {
          port = 8080
        }
      }
    }
    scaling {
      max_instance_count = 2
      min_instance_count = 0
    }
  }
  traffic {
    percent  = 100
    revision = null
    tag      = null
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
  }

  lifecycle {
    # GitHub Actions deploys new images; client fields change with every gcloud version.
    ignore_changes = [client, client_version, template[0].containers[0].image]
  }
}

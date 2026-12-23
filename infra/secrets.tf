resource "google_secret_manager_secret" "db_password" {
  annotations         = {}
  deletion_policy     = "DELETE"
  deletion_protection = false
  labels              = {}
  project             = "seoul-transit-prod"
  secret_id           = "db-password"
  tags                = null
  ttl                 = null
  version_aliases     = {}
  version_destroy_ttl = null
  replication {
    auto {
    }
  }
}

resource "google_secret_manager_secret" "pipeline_db_url" {
  annotations         = {}
  deletion_policy     = "DELETE"
  deletion_protection = false
  labels              = {}
  project             = "seoul-transit-prod"
  secret_id           = "pipeline-db-url"
  tags                = null
  ttl                 = null
  version_aliases     = {}
  version_destroy_ttl = null
  replication {
    auto {
    }
  }
}

resource "google_secret_manager_secret" "seoul_bus_api_key" {
  annotations         = {}
  deletion_policy     = "DELETE"
  deletion_protection = false
  labels              = {}
  project             = "seoul-transit-prod"
  secret_id           = "seoul-bus-api-key"
  tags                = null
  ttl                 = null
  version_aliases     = {}
  version_destroy_ttl = null
  replication {
    auto {
    }
  }
}

resource "google_secret_manager_secret" "seoul_hourly_api_key" {
  annotations         = {}
  deletion_policy     = "DELETE"
  deletion_protection = false
  labels              = {}
  project             = "seoul-transit-prod"
  secret_id           = "seoul-hourly-api-key"
  tags                = null
  ttl                 = null
  version_aliases     = {}
  version_destroy_ttl = null
  replication {
    auto {
    }
  }
}

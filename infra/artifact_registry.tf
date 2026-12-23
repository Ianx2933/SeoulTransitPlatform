resource "google_artifact_registry_repository" "app" {
  cleanup_policy_dry_run = false
  deletion_policy        = "DELETE"
  description            = null
  format                 = "DOCKER"
  kms_key_name           = null
  labels                 = {}
  location               = "asia-northeast3"
  mode                   = "STANDARD_REPOSITORY"
  project                = "seoul-transit-prod"
  repository_id          = "app"
  cleanup_policies {
    action = "DELETE"
    id     = "delete-older-than-30-days"
    condition {
      newer_than            = null
      older_than            = "2592000s"
      package_name_prefixes = []
      tag_prefixes          = []
      tag_state             = "ANY"
      version_name_prefixes = []
    }
  }
  cleanup_policies {
    action = "KEEP"
    id     = "keep-10-most-recent"
    most_recent_versions {
      keep_count            = 10
      package_name_prefixes = []
    }
  }
  vulnerability_scanning_config {
    enablement_config = null
  }
}

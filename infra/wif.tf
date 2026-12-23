resource "google_iam_workload_identity_pool" "github" {
  deletion_policy           = "DELETE"
  description               = null
  disabled                  = false
  display_name              = "GitHub Actions"
  project                   = "seoul-transit-prod"
  workload_identity_pool_id = "github"
}

resource "google_iam_workload_identity_pool_provider" "github" {
  attribute_condition = "assertion.repository=='Ianx2933/SeoulTransitPlatform' && assertion.ref=='refs/heads/main'"
  attribute_mapping = {
    "attribute.ref"        = "assertion.ref"
    "attribute.repository" = "assertion.repository"
    "google.subject"       = "assertion.sub"
  }
  deletion_policy                    = "DELETE"
  description                        = null
  disabled                           = false
  display_name                       = "GitHub"
  project                            = "seoul-transit-prod"
  workload_identity_pool_id          = "github"
  workload_identity_pool_provider_id = "github"
  oidc {
    allowed_audiences = []
    issuer_uri        = "https://token.actions.githubusercontent.com"
    jwks_json         = null
  }
}

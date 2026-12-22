#!/usr/bin/env bash
# One-time setup, run in Cloud Shell (bash), not PowerShell.
# Lets GitHub Actions in Ianx2933/SeoulTransitPlatform (main branch only) deploy
# without a key file: GitHub's OIDC token is exchanged for a short-lived token of
# the github-deployer service account (Workload Identity Federation).
set -euo pipefail

PROJECT=seoul-transit-prod
PROJECT_NUMBER=183095150881
REPO=Ianx2933/SeoulTransitPlatform
REGION=asia-northeast3
POOL=github
PROVIDER=github
SA_NAME=github-deployer
SA="${SA_NAME}@${PROJECT}.iam.gserviceaccount.com"

gcloud config set project "$PROJECT"
gcloud services enable iamcredentials.googleapis.com sts.googleapis.com

gcloud iam workload-identity-pools describe "$POOL" --location=global >/dev/null 2>&1 || \
  gcloud iam workload-identity-pools create "$POOL" --location=global --display-name="GitHub Actions"

gcloud iam workload-identity-pools providers describe "$PROVIDER" --location=global \
  --workload-identity-pool="$POOL" >/dev/null 2>&1 || \
  gcloud iam workload-identity-pools providers create-oidc "$PROVIDER" --location=global \
    --workload-identity-pool="$POOL" --display-name="GitHub" \
    --issuer-uri="https://token.actions.githubusercontent.com" \
    --attribute-mapping="google.subject=assertion.sub,attribute.repository=assertion.repository,attribute.ref=assertion.ref" \
    --attribute-condition="assertion.repository=='${REPO}' && assertion.ref=='refs/heads/main'"

gcloud iam service-accounts describe "$SA" >/dev/null 2>&1 || \
  gcloud iam service-accounts create "$SA_NAME" --display-name="GitHub Actions deployer"

# Deploy a new Cloud Run revision, push images, deploy Firebase Hosting. Nothing else.
for ROLE in roles/run.developer roles/artifactregistry.writer roles/firebasehosting.admin roles/serviceusage.serviceUsageConsumer; do
  gcloud projects add-iam-policy-binding "$PROJECT" --member="serviceAccount:${SA}" \
    --role="$ROLE" --condition=None --quiet >/dev/null
done

# A revision runs as the service's own account, so the deployer must be allowed to act as it.
RUNTIME_SA=$(gcloud run services describe transit-api --region="$REGION" \
  --format='value(spec.template.spec.serviceAccountName)')
echo "transit-api runs as: ${RUNTIME_SA}"
gcloud iam service-accounts add-iam-policy-binding "$RUNTIME_SA" \
  --member="serviceAccount:${SA}" --role=roles/iam.serviceAccountUser --quiet >/dev/null

# Only this repository's tokens may use the deployer.
gcloud iam service-accounts add-iam-policy-binding "$SA" --role=roles/iam.workloadIdentityUser \
  --member="principalSet://iam.googleapis.com/projects/${PROJECT_NUMBER}/locations/global/workloadIdentityPools/${POOL}/attribute.repository/${REPO}" \
  --quiet >/dev/null

echo
echo "Done. The workflows use:"
echo "  workload_identity_provider: projects/${PROJECT_NUMBER}/locations/global/workloadIdentityPools/${POOL}/providers/${PROVIDER}"
echo "  service_account:            ${SA}"

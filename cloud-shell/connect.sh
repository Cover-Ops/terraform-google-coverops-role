#!/usr/bin/env bash
# Gives CoverOps (coverops.dev) read-only access to one Google Cloud project. No key is made. Apache 2.0.
# Usage: bash connect.sh [project-id]
(
echo "Google account: $(gcloud config get-value account 2>/dev/null)"
PROJECT_ID="${1:-}"
if [ -z "$PROJECT_ID" ]; then
  # Apps Script makes hidden projects named sys-...; nobody connects those.
  LIST=$(gcloud projects list --filter="lifecycleState=ACTIVE AND NOT projectId:sys-*" --sort-by=projectId --format="value(projectId,name)" 2>/dev/null)
  if [ -z "$LIST" ]; then echo "This Google account has no projects. Open the page again and pick another account."; exit 1; fi
  echo; echo "Your projects:"; echo "$LIST" | awk -F'\t' '{ printf "%4d  %s  (%s)\n", NR, $1, $2 }'; echo
  read -r -p "Which one should CoverOps read? Type its number, then Enter: " PICK </dev/tty
  case "$PICK" in
    ''|*[!0-9]*) PROJECT_ID="$PICK" ;;
    *) PROJECT_ID=$(echo "$LIST" | sed -n "${PICK}p" | cut -f1) ;;
  esac
fi
if ! gcloud projects describe "$PROJECT_ID" >/dev/null 2>&1; then echo "That is not one of your projects. Run the script again."; exit 1; fi
echo; echo "Giving CoverOps read-only access to $PROJECT_ID. This takes about a minute."
SA_NAME=coverops-reader
FAILED=""
step() { for i in 1 2 3 4 5; do "$@" >/dev/null 2>/tmp/coverops-step && return; sleep 5; done; echo "This did not work: $*"; cat /tmp/coverops-step; FAILED=yes; }

# 0. Turn on the APIs CoverOps reads (no cost; a new project has them off)
step gcloud services enable cloudasset.googleapis.com compute.googleapis.com monitoring.googleapis.com bigquery.googleapis.com recommender.googleapis.com logging.googleapis.com iam.googleapis.com iamcredentials.googleapis.com sts.googleapis.com --project="$PROJECT_ID"

# 1. A service account for CoverOps to authenticate as
SA_EMAIL="$SA_NAME@$PROJECT_ID.iam.gserviceaccount.com"
gcloud iam service-accounts describe "$SA_NAME@$PROJECT_ID.iam.gserviceaccount.com" --project="$PROJECT_ID" >/dev/null 2>&1 || step gcloud iam service-accounts create "$SA_NAME" --project="$PROJECT_ID" --display-name="CoverOps"

# 2. Read-only roles
step gcloud projects add-iam-policy-binding "$PROJECT_ID" \
  --member="serviceAccount:$SA_EMAIL" --role="roles/cloudasset.viewer" --condition=None

step gcloud projects add-iam-policy-binding "$PROJECT_ID" \
  --member="serviceAccount:$SA_EMAIL" --role="roles/monitoring.viewer" --condition=None

step gcloud projects add-iam-policy-binding "$PROJECT_ID" \
  --member="serviceAccount:$SA_EMAIL" --role="roles/compute.viewer" --condition=None

step gcloud projects add-iam-policy-binding "$PROJECT_ID" \
  --member="serviceAccount:$SA_EMAIL" --role="roles/bigquery.jobUser" --condition=None

step gcloud projects add-iam-policy-binding "$PROJECT_ID" \
  --member="serviceAccount:$SA_EMAIL" --role="roles/recommender.computeViewer" --condition=None

step gcloud projects add-iam-policy-binding "$PROJECT_ID" \
  --member="serviceAccount:$SA_EMAIL" --role="roles/recommender.cloudsqlViewer" --condition=None

step gcloud projects add-iam-policy-binding "$PROJECT_ID" \
  --member="serviceAccount:$SA_EMAIL" --role="roles/recommender.containerDiagnosisViewer" --condition=None

# Who changed what: Google's audit log only. Application logs stay closed to CoverOps.
step gcloud projects add-iam-policy-binding "$PROJECT_ID" --member="serviceAccount:$SA_EMAIL" --role="roles/logging.viewAccessor" \
  --condition="title=CoverOps_audit_log_only,expression=resource.name==\"projects/$PROJECT_ID/locations/global/buckets/_Required/views/_AllLogs\""

# 3. Keyless (#548): a workload identity pool that trusts CoverOps' AWS identity
PROJECT_NUMBER=$(gcloud projects describe "$PROJECT_ID" --format='value(projectNumber)')
gcloud iam workload-identity-pools create coverops --project="$PROJECT_ID" --location=global --display-name="CoverOps" >/dev/null 2>&1 || gcloud iam workload-identity-pools undelete coverops --project="$PROJECT_ID" --location=global >/dev/null 2>&1
gcloud iam workload-identity-pools providers undelete coverops-aws --project="$PROJECT_ID" --location=global --workload-identity-pool=coverops >/dev/null 2>&1
# One that is there already is set to the same values, so running this again repairs it.
if gcloud iam workload-identity-pools providers describe coverops-aws --project="$PROJECT_ID" --location=global --workload-identity-pool=coverops >/dev/null 2>&1; then VERB=update-oidc; else VERB=create-oidc; fi
step gcloud iam workload-identity-pools providers "$VERB" coverops-aws --project="$PROJECT_ID" \
  --location=global --workload-identity-pool=coverops \
  --issuer-uri="https://a1a99795-35af-4554-9ceb-427b45a5c526.tokens.sts.global.api.aws" \
  --attribute-mapping="google.subject=assertion.sub" \
  --attribute-condition="assertion.sub == 'arn:aws:iam::007576455930:role/coverops-instance'"
step gcloud iam service-accounts add-iam-policy-binding "$SA_EMAIL" --project="$PROJECT_ID" \
  --role=roles/iam.workloadIdentityUser \
  --member="principal://iam.googleapis.com/projects/$PROJECT_NUMBER/locations/global/workloadIdentityPools/coverops/subject/arn:aws:iam::007576455930:role/coverops-instance"

# Billing export (for real costs, not estimates): let CoverOps read only that dataset, then paste its name
# BILLING_DATASET=<dataset-name>
# bq add-iam-policy-binding --member="serviceAccount:$SA_EMAIL" --role=roles/bigquery.dataViewer "$PROJECT_ID:$BILLING_DATASET"

# Fallback only if your organisation blocks workload identity pools: a key, pasted into CoverOps
# gcloud iam service-accounts keys create coverops-key.json --iam-account="$SA_EMAIL"

# 4. One line to paste into CoverOps (no key is created or shared)
if [ -n "$FAILED" ]; then echo "Some steps did not work. Read the lines above, then run this script again: it is safe to repeat."; else echo; echo "Ready. Paste this line into CoverOps: projects/$PROJECT_NUMBER/locations/global/workloadIdentityPools/coverops/providers/coverops-aws $SA_EMAIL"; fi
)

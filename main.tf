# CoverOps Marketplace kit: the read-only access the CoverOps Platform uses on one Google Cloud project.
# The same roles the CoverOps connect screen shows. No key is created: CoverOps signs in through
# Workload Identity Federation, and the pool trusts one identity only. Apache 2.0.

locals {
  roles = concat(
    ["roles/cloudasset.viewer", "roles/monitoring.viewer", "roles/compute.viewer", "roles/bigquery.jobUser"],
    var.read_savings_advice ? ["roles/recommender.computeViewer", "roles/recommender.cloudsqlViewer", "roles/recommender.containerDiagnosisViewer"] : [],
  )
  apis = ["cloudasset", "compute", "monitoring", "bigquery", "recommender", "logging", "iam", "iamcredentials", "sts"]
}

resource "google_project_service" "this" {
  for_each           = toset(local.apis)
  project            = var.project_id
  service            = "${each.value}.googleapis.com"
  disable_on_destroy = false
}

resource "google_service_account" "reader" {
  project      = var.project_id
  account_id   = var.service_account_id
  display_name = "CoverOps (coverops-gcp-coverops-role)"
  depends_on   = [google_project_service.this]
}

resource "google_project_iam_member" "read" {
  for_each = toset(local.roles)
  project  = var.project_id
  role     = each.value
  member   = "serviceAccount:${google_service_account.reader.email}"
}

# Who changed what: Google's admin audit log only. The condition keeps application logs closed to CoverOps.
resource "google_project_iam_member" "audit_log" {
  count   = var.read_change_history ? 1 : 0
  project = var.project_id
  role    = "roles/logging.viewAccessor"
  member  = "serviceAccount:${google_service_account.reader.email}"

  condition {
    title      = "CoverOps_audit_log_only"
    expression = "resource.name == \"projects/${var.project_id}/locations/global/buckets/_Required/views/_AllLogs\""
  }
}

# What Google charged: read access to the billing export dataset, and to nothing else in BigQuery.
resource "google_bigquery_dataset_iam_member" "billing" {
  count      = var.billing_dataset == "" ? 0 : 1
  project    = var.project_id
  dataset_id = var.billing_dataset
  role       = "roles/bigquery.dataViewer"
  member     = "serviceAccount:${google_service_account.reader.email}"
}

resource "google_iam_workload_identity_pool" "coverops" {
  project                   = var.project_id
  workload_identity_pool_id = var.pool_id
  display_name              = "CoverOps"
  description               = "coverops-gcp-coverops-role"
  depends_on                = [google_project_service.this]
}

resource "google_iam_workload_identity_pool_provider" "coverops" {
  project                            = var.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.coverops.workload_identity_pool_id
  workload_identity_pool_provider_id = "coverops-aws"
  attribute_mapping                  = { "google.subject" = "assertion.sub" }
  attribute_condition                = "assertion.sub == '${var.coverops_subject}'"

  oidc {
    issuer_uri = var.coverops_issuer
  }
}

resource "google_service_account_iam_member" "sign_in" {
  service_account_id = google_service_account.reader.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principal://iam.googleapis.com/${google_iam_workload_identity_pool.coverops.name}/subject/${var.coverops_subject}"
}

# Fixes, only when allow_fixes is true: a second service account, so taking it away never stops the reading.
# It holds one role with the listed permissions, and may read alerts to undo a change that breaks something.
resource "google_service_account" "writer" {
  count        = var.allow_fixes ? 1 : 0
  project      = var.project_id
  account_id   = var.writer_account_id
  display_name = "CoverOps writer (coverops-gcp-coverops-role)"
  depends_on   = [google_project_service.this]
}

resource "google_project_iam_custom_role" "operator" {
  count       = var.allow_fixes ? 1 : 0
  project     = var.project_id
  role_id     = var.operator_role_id
  title       = "CoverOps Operator"
  description = "Lets CoverOps make only the changes you switched on, and only after a person approves each one."
  permissions = var.fix_permissions
}

resource "google_project_iam_member" "operator" {
  count   = var.allow_fixes ? 1 : 0
  project = var.project_id
  role    = google_project_iam_custom_role.operator[0].id
  member  = "serviceAccount:${google_service_account.writer[0].email}"
}

resource "google_project_iam_member" "writer_alerts" {
  count   = var.allow_fixes ? 1 : 0
  project = var.project_id
  role    = "roles/monitoring.alertViewer"
  member  = "serviceAccount:${google_service_account.writer[0].email}"
}

resource "google_service_account_iam_member" "writer_sign_in" {
  count              = var.allow_fixes ? 1 : 0
  service_account_id = google_service_account.writer[0].name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principal://iam.googleapis.com/${google_iam_workload_identity_pool.coverops.name}/subject/${var.coverops_subject}"
}

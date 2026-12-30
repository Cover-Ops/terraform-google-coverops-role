output "workload_identity_provider" {
  description = "Paste into CoverOps: Workload identity provider."
  value       = google_iam_workload_identity_pool_provider.coverops.name
}

output "service_account_email" {
  description = "Paste into CoverOps: Service account email."
  value       = google_service_account.reader.email
}

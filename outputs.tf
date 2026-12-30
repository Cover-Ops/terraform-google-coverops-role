output "workload_identity_provider" {
  description = "Paste into CoverOps: Workload identity provider."
  value       = google_iam_workload_identity_pool_provider.coverops.name
}

output "service_account_email" {
  description = "Paste into CoverOps: Service account email."
  value       = google_service_account.reader.email
}

output "writer_email" {
  description = "Only with allow_fixes. Paste into CoverOps, on the account's page: Connect write access."
  value       = one(google_service_account.writer[*].email)
}

# CoverOps may read acme-prod, and change nothing.
provider "google" {
  project = "acme-prod"
}

module "coverops_role" {
  source = "../.."
  # After publishing: source = "github.com/Cover-Ops/terraform-google-coverops-role?ref=v0.2.1"

  project_id       = "acme-prod"
  coverops_issuer  = "https://00000000-0000-0000-0000-000000000000.tokens.sts.global.api.aws" # from the connect screen
  coverops_subject = "arn:aws:iam::123456789012:role/from-the-connect-screen"
}

output "workload_identity_provider" {
  value = module.coverops_role.workload_identity_provider
}

output "service_account_email" {
  value = module.coverops_role.service_account_email
}

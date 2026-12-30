variable "project_id" {
  description = "The Google Cloud project CoverOps may read."
  type        = string
}

variable "coverops_issuer" {
  description = "The CoverOps issuer URL, shown on the connect screen."
  type        = string
  validation {
    condition     = can(regex("^https://[a-z0-9.-]+\\.tokens\\.sts\\.global\\.api\\.aws$", var.coverops_issuer))
    error_message = "Copy the issuer URL from the CoverOps connect screen. It ends in .tokens.sts.global.api.aws."
  }
}

variable "coverops_subject" {
  description = "The CoverOps role ARN, shown on the connect screen. Only this identity may sign in."
  type        = string
  validation {
    condition     = can(regex("^arn:aws:iam::[0-9]{12}:role/[A-Za-z0-9+=,.@_/-]+$", var.coverops_subject))
    error_message = "Copy the role ARN from the CoverOps connect screen."
  }
}

variable "read_savings_advice" {
  description = "Let CoverOps read Google's own savings recommendations."
  type        = bool
  default     = true
}

variable "read_change_history" {
  description = "Let CoverOps read who changed what, from the admin audit log only. Application logs stay closed."
  type        = bool
  default     = true
}

variable "billing_dataset" {
  description = "BigQuery dataset with your billing export, for billed costs instead of estimates. Empty: not shared."
  type        = string
  default     = ""
}

variable "service_account_id" {
  description = "Name of the service account CoverOps acts as."
  type        = string
  default     = "coverops-reader"
}

variable "pool_id" {
  description = "Name of the workload identity pool. Google keeps a deleted pool's name for 30 days."
  type        = string
  default     = "coverops"
}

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

variable "allow_fixes" {
  description = "Also create the separate identity that applies fixes you approve in CoverOps. Off: CoverOps can only read."
  type        = bool
  default     = false
}

variable "fix_permissions" {
  description = "What that identity may do. The default covers stopping and starting servers, and deleting unused disks and addresses. The account's page in CoverOps lists what your switched-on fixes need."
  type        = list(string)
  default = [
    "compute.instances.get", "compute.instances.stop", "compute.instances.start",
    "compute.disks.get", "compute.disks.createSnapshot", "compute.disks.create", "compute.disks.setLabels", "compute.disks.delete",
    "compute.snapshots.create", "compute.snapshots.get", "compute.snapshots.useReadOnly",
    "compute.addresses.get", "compute.addresses.delete",
    "compute.zoneOperations.get", "compute.regionOperations.get",
  ]
  validation {
    condition     = length(var.fix_permissions) > 0 && alltrue([for p in var.fix_permissions : can(regex("^[a-z][A-Za-z0-9]*(\\.[A-Za-z0-9]+){2}$", p))])
    error_message = "List single permissions such as compute.instances.stop, never a role or a wildcard."
  }
}

variable "writer_account_id" {
  description = "Name of the service account for fixes."
  type        = string
  default     = "coverops-writer"
}

variable "operator_role_id" {
  description = "ID of the role for fixes. Google keeps a deleted role's ID for up to 44 days."
  type        = string
  default     = "coverOpsOperator"
}

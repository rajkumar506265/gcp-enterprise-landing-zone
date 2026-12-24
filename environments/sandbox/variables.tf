variable "folder_id" {
  type        = string
  description = "Existing authorized folder ID (numeric, without folders/)."
  validation {
    condition     = can(regex("^[0-9]+$", var.folder_id))
    error_message = "Provide a numeric folder ID."
  }
}

variable "billing_account" {
  type        = string
  description = "Billing account ID, not a credential."
}

variable "project_ids" {
  type = object({
    host     = string
    workload = string
    archive  = string
  })
  validation {
    condition = length(distinct(values(var.project_ids))) == 3 && alltrue([
      for id in values(var.project_ids) : can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", id))
    ])
    error_message = "Provide three distinct, valid Google Cloud project IDs."
  }
}

variable "region" {
  type    = string
  default = "asia-south1"
}

variable "subnet_cidr" {
  type    = string
  default = "10.42.0.0/24"
  validation {
    condition     = can(cidrnetmask(var.subnet_cidr))
    error_message = "Provide a valid IPv4 CIDR."
  }
}

variable "network_users" {
  type        = set(string)
  default     = []
  description = "Authorized subnet users in IAM member syntax."
  validation {
    condition = alltrue([
      for member in var.network_users : can(regex("^(user|group|serviceAccount):[^@ ]+@[^@ ]+$", member))
    ])
    error_message = "Only explicit user, group or service account members are allowed."
  }
}

variable "enable_key_creation_guardrail" {
  type    = bool
  default = false
}

variable "enable_log_archive" {
  type    = bool
  default = false
}

variable "location" {
  type    = string
  default = "uaenorth"
}

variable "environment" {
  type    = string
  default = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "project" {
  type    = string
  default = "travel"
}

variable "sql_admin_username" {
  description = "SQL Server admin username"
  type        = string
  default     = "sqladmin"
}

variable "sql_admin_password" {
  type      = string
  sensitive = true
}

variable "vm_admin_username" {
  type    = string
  default = "amgad"
}

variable "vm_admin_password" {
  type      = string
  sensitive = true
}

variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "ssl_certificate_password" {
  description = "PFX certificate password"
  type        = string
  sensitive   = true
}

variable "ssl_certificate_data" {
  description = "Base64 encoded PFX certificate"
  type        = string
  sensitive   = true
}
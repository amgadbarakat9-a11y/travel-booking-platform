variable "prefix" {
  type = string
}
variable "suffix" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "subnet_apps_id" {
  type = string
}

variable "kv_uri" {
  type = string
}

variable "booking_api_identity_id" {
  type = string
}

variable "booking_api_identity_client_id" {
  type = string
}

variable "search_api_identity_id" {
  type = string
}

variable "search_api_identity_client_id" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "subnet_vm_id" {
  type = string
}

variable "vm_admin_username" {
  type = string
}


variable "vm_admin_password" {
  type      = string
  sensitive = true
}

variable "application_insights_connection_string" {
  type = string
    default = ""

}
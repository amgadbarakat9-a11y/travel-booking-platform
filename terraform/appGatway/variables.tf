variable "prefix" { type = string }

variable "location" { type = string }

variable "resource_group_name" {
  type = string
}

variable "subnet_agw_id" {
  type = string
}

variable "booking_api_fqdn" {
  type = string
}

variable "search_api_fqdn" {
  type = string
}

variable "frontend_vm_private_ip" {
  type = string
}

variable "ssl_certificate_data" {
  type      = string
  sensitive = true
}

variable "ssl_certificate_password" {
  type      = string
  sensitive = true
}

variable "tags" {
  type = map(string)
}
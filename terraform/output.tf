output "application_gateway_public_ip" {
  value = module.gateway.public_ip_address
}

output "booking_api_url" {
  description = "Booking API URL"
  value       = "https://${module.compute.booking_api_fqdn}"
}
output "search_api_url" {
  description = "Search API URL"
  value       = "https://${module.compute.search_api_fqdn}"
}

output "key_vault_name" {
  description = "Key Vault reference"
  value       = module.security.key_vault_name
}
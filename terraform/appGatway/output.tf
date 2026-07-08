output "agw_id" {
  value = azurerm_application_gateway.main.id
}

output "agw_name" {
  value = azurerm_application_gateway.main.name
}

output "public_ip_address" {
  value = azurerm_public_ip.agw.ip_address
}

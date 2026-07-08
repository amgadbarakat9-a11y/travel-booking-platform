output "key_vault_id" {
  value = azurerm_key_vault.main.id
}

output "key_vault_name" {
  value = azurerm_key_vault.main.name
}

output "booking_identity_id" {
  value = azurerm_user_assigned_identity.booking_api.id
}

output "booking_principal_id" {
  value = azurerm_user_assigned_identity.booking_api.principal_id
}

output "search_identity_id" {
  value = azurerm_user_assigned_identity.search_api.id
}

output "search_principal_id" {
  value = azurerm_user_assigned_identity.search_api.principal_id
}

output "key_vault_uri" {
  value = azurerm_key_vault.main.vault_uri
}

output "booking_api_identity_id" {
  value = azurerm_user_assigned_identity.booking_api.id
}

output "booking_api_identity_client_id" {
  value = azurerm_user_assigned_identity.booking_api.client_id
}

output "search_api_identity_id" {
  value = azurerm_user_assigned_identity.search_api.id
}

output "search_api_identity_client_id" {
  value = azurerm_user_assigned_identity.search_api.client_id
}
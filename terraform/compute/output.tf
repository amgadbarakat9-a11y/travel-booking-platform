output "booking_api_id" {
  value = azurerm_linux_web_app.booking_api.id
}

output "booking_api_hostname" {
  value = azurerm_linux_web_app.booking_api.default_hostname
}

output "search_api_id" {
  value = azurerm_linux_web_app.search_api.id
}

output "search_api_hostname" {
  value = azurerm_linux_web_app.search_api.default_hostname
}

output "service_plan_id" {
  value = azurerm_service_plan.main.id
}

output "vm_id" {
  value = azurerm_linux_virtual_machine.frontend.id
}

output "vm_private_ip" {
  value = azurerm_network_interface.vm.private_ip_address
}

output "vm_nic_id" {
  value = azurerm_network_interface.vm.id
}

output "booking_api_fqdn" {
  value = azurerm_linux_web_app.booking_api.default_hostname
}

output "search_api_fqdn" {
  value = azurerm_linux_web_app.search_api.default_hostname
}

output "frontend_vm_private_ip" {
  value = azurerm_network_interface.vm.private_ip_address
}

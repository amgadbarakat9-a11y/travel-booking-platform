output "vnet_id" {
  value = azurerm_virtual_network.main.id
}
output "subnet_agw_id" {
  value = azurerm_subnet.agw.id
}
output "subnet_apps_id" {
  value = azurerm_subnet.apps.id
}
output "subnet_vm_id" {
  value = azurerm_subnet.vm.id
}
output "subnet_data_id" {
  value = azurerm_subnet.data.id
}

output "subnet_bastion_id" {
  value = azurerm_subnet.bastion.id
}

output "vnet_name" {
  value = azurerm_virtual_network.main.name
}
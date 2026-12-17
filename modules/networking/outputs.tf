output "vnet_id" {
  value = azurerm_virtual_network.vnet.id
}

output "worker_subnet_id" {
  value = azurerm_subnet.worker_subnet.id
}

output "container_environment_id" {
  value = azurerm_container_app_environment.cae.id
}

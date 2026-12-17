output "resource_group_name" {
  description = "Olusturulan Kaynak Grubu adi"
  value       = azurerm_resource_group.rg.name
}

output "vnet_id" {
  description = "Sanal Ag kimligi"
  value       = azurerm_virtual_network.vnet.id
}

output "storage_account_primary_blob_endpoint" {
  description = "Storage Account Blob erisim adresi"
  value       = azurerm_storage_account.storage.primary_blob_endpoint
}

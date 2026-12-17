output "resource_group_name" {
  description = "Ana Kaynak Grubu adi"
  value       = azurerm_resource_group.rg.name
}

output "vnet_id" {
  description = "Sanal Ag kimligi"
  value       = module.networking.vnet_id
}

output "container_environment_id" {
  description = "Docker konteynerleri icin Azure Container Apps Ortam kimligi"
  value       = module.networking.container_environment_id
}

output "key_vault_uri" {
  description = "Azure Key Vault dijital kasa adresi"
  value       = module.security.key_vault_uri
}

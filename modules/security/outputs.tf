output "key_vault_uri" {
  description = "Olusturulan Azure Key Vault erisim adresi"
  value       = azurerm_key_vault.kv.vault_uri
}

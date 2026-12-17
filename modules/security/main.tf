# Mevcut Azure kiraci (Tenant) bilgisini otomatik cek
data "azurerm_client_config" "current" {}

# 1. Kurumsal Dijital Kasa (Azure Key Vault)
resource "azurerm_key_vault" "kv" {
  name                       = "kv-${var.project_name}-${var.environment}-01"
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  purge_protection_enabled   = true
  soft_delete_retention_days = 7

  # Kasaya sadece bizim ozel agimizdan erisilebilsin
  network_acls {
    default_action             = "Deny"
    bypass                     = "AzureServices"
    virtual_network_subnet_ids = [var.allowed_subnet_id]
  }
}

# 2. Depolama Baglanti Sifresini Kasaya Gizli Anahtar (Secret) Olarak Kaydet
resource "azurerm_key_vault_secret" "storage_conn" {
  name         = "StorageConnectionString"
  value        = var.storage_connection_string
  key_vault_id = azurerm_key_vault.kv.id
}

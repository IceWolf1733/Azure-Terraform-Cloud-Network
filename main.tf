# 1. Ana Kaynak Grubu
resource "azurerm_resource_group" "rg" {
  name     = "rg-${var.project_name}-${var.environment}"
  location = var.location
}

# 2. Ag ve Konteyner Modulu (VNet, 3 Subnet, NSG, Container Apps Environment)
module "networking" {
  source              = "./modules/networking"
  project_name        = var.project_name
  environment         = var.environment
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

# 3. Izole Depolama Hesabi (Storage Account)
resource "azurerm_storage_account" "storage" {
  name                     = "st${var.project_name}${var.environment}01"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  network_rules {
    default_action             = "Deny"
    virtual_network_subnet_ids = [module.networking.worker_subnet_id]
  }
}

# 4. Guvenlik Modulu (Azure Key Vault ve Secret Saklama)
module "security" {
  source                    = "./modules/security"
  project_name              = var.project_name
  environment               = var.environment
  location                  = azurerm_resource_group.rg.location
  resource_group_name       = azurerm_resource_group.rg.name
  storage_connection_string = azurerm_storage_account.storage.primary_connection_string
  allowed_subnet_id         = module.networking.worker_subnet_id
}

# 1. Kaynak Grubu (Tum kaynaklari tutan ana klasor)
resource "azurerm_resource_group" "rg" {
  name     = "rg-${var.project_name}-${var.environment}"
  location = var.location
}

# 2. Sanal Ag (VNet - Ozel bulut agimiz)
resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-${var.project_name}-${var.environment}"
  address_space       = ["10.0.0.0/16"] # 65.536 IP adreslik ozel alan
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

# 3. Alt Ag 1: Web API Katmani
resource "azurerm_subnet" "web_subnet" {
  name                 = "snet-web-api"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"] # 256 IP adresi
}

# 4. Alt Ag 2: Arka Plan Isleyici (Worker) Katmani ve Depolama Erisimi
resource "azurerm_subnet" "worker_subnet" {
  name                 = "snet-worker"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.2.0/24"]
  service_endpoints    = ["Microsoft.Storage"] # Depolama alanina guvenli tunel
}

# 5. Depolama Hesabi (Storage Account)
resource "azurerm_storage_account" "storage" {
  name                     = "st${var.project_name}${var.environment}01"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  # Guvenlik: Dis dunyadan erisimi kapat, sadece bizim alt agimizdan izin ver
  network_rules {
    default_action             = "Deny"
    virtual_network_subnet_ids = [azurerm_subnet.worker_subnet.id]
  }
}
# 6. Ag Guvenlik Grubu (Firewall Kurallari)
resource "azurerm_network_security_group" "web_nsg" {
  name                = "nsg-web-${var.project_name}-${var.environment}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  # Sadece guvenli HTTPS (443) trafigine izin ver
  security_rule {
    name                       = "AllowHTTPS"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# Guvenlik grubunu Web API alt agina bagla
resource "azurerm_subnet_network_security_group_association" "web_nsg_assoc" {
  subnet_id                 = azurerm_subnet.web_subnet.id
  network_security_group_id = azurerm_network_security_group.web_nsg.id
}

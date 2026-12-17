# 1. Ana Sanal Ag (VNet)
resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-${var.project_name}-${var.environment}"
  address_space       = ["10.0.0.0/16"]
  location            = var.location
  resource_group_name = var.resource_group_name
}

# 2. Alt Ag 1: Web API Katmani
resource "azurerm_subnet" "web_subnet" {
  name                 = "snet-web-api"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

# 3. Alt Ag 2: Worker Katmani (Key Vault ve Storage erisimli)
resource "azurerm_subnet" "worker_subnet" {
  name                 = "snet-worker"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.2.0/24"]
  service_endpoints    = ["Microsoft.Storage", "Microsoft.KeyVault"]
}

# 4. Alt Ag 3: Docker Konteyner Ortami Icin Ozel Alt Ag
resource "azurerm_subnet" "container_subnet" {
  name                 = "snet-containers"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.4.0/23"] # Container Apps en az /23 blok ister
}

# 5. Ag Guvenlik Grubu (NSG)
resource "azurerm_network_security_group" "web_nsg" {
  name                = "nsg-web-${var.project_name}-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name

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

resource "azurerm_subnet_network_security_group_association" "web_nsg_assoc" {
  subnet_id                 = azurerm_subnet.web_subnet.id
  network_security_group_id = azurerm_network_security_group.web_nsg.id
}

# 6. Azure Container Apps Ortami (Ilk projedeki Docker imajini calistiracak bulut ortami)
resource "azurerm_container_app_environment" "cae" {
  name                           = "cae-${var.project_name}-${var.environment}"
  location                       = var.location
  resource_group_name            = var.resource_group_name
  infrastructure_subnet_id       = azurerm_subnet.container_subnet.id
  internal_load_balancer_enabled = true
}

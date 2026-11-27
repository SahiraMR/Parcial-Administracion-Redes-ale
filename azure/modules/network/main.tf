locals {
  tags = {
    Project   = "Parcial-Redes"
    ManagedBy = "Terraform"
    Cloud     = "Azure"
  }
}

resource "azurerm_resource_group" "principal" {
  name     = "rg-parcial-redes"
  location = var.location
  tags     = local.tags
}

resource "azurerm_virtual_network" "principal" {
  name                = "vnet-parcial-azure"
  location            = var.location
  resource_group_name = azurerm_resource_group.principal.name
  address_space       = [var.vnet_cidr]
  tags                = local.tags
}

resource "azurerm_subnet" "gateway" {
  name                 = "GatewaySubnet"
  resource_group_name  = azurerm_resource_group.principal.name
  virtual_network_name = azurerm_virtual_network.principal.name
  address_prefixes     = [var.subnets["GatewaySubnet"]]
}

resource "azurerm_subnet" "procesamiento" {
  name                            = "subnet-procesamiento"
  resource_group_name             = azurerm_resource_group.principal.name
  virtual_network_name            = azurerm_virtual_network.principal.name
  address_prefixes                = [var.subnets["procesamiento"]]
  default_outbound_access_enabled = false
}

resource "azurerm_subnet" "almacenamiento" {
  name                 = "subnet-almacenamiento"
  resource_group_name  = azurerm_resource_group.principal.name
  virtual_network_name = azurerm_virtual_network.principal.name
  address_prefixes     = [var.subnets["almacenamiento"]]

  service_endpoints = ["Microsoft.Storage"]

  delegation {
    name = "delegacion-postgresql"

    service_delegation {
      name = "Microsoft.DBforPostgreSQL/flexibleServers"

      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action"
      ]
    }
  }
}

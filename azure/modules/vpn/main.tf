resource "azurerm_public_ip" "vpn" {
  name                = "pip-vpn-parcial"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    Project   = "Parcial-Redes"
    ManagedBy = "Terraform"
  }
}

resource "azurerm_virtual_network_gateway" "principal" {
  name                = "vgw-parcial-azure"
  location            = var.location
  resource_group_name = var.resource_group_name

  type          = "Vpn"
  vpn_type      = "RouteBased"
  active_active = false
  bgp_enabled   = false
  sku           = "VpnGw1AZ"

  ip_configuration {
    name                          = "vpn-ipconfig"
    public_ip_address_id          = azurerm_public_ip.vpn.id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = var.gateway_subnet_id
  }

  tags = {
    Project   = "Parcial-Redes"
    ManagedBy = "Terraform"
  }
}

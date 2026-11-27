resource "azurerm_route_table" "procesamiento" {
  name                = "rt-procesamiento"
  location            = var.location
  resource_group_name = module.network.resource_group_name

  bgp_route_propagation_enabled = true

  tags = {
    Project   = "Parcial-Redes"
    ManagedBy = "Terraform"
  }
}

resource "azurerm_route" "retorno_aws" {
  name                = "retorno-aws"
  resource_group_name = module.network.resource_group_name
  route_table_name    = azurerm_route_table.procesamiento.name
  address_prefix      = "172.16.0.32/27"
  next_hop_type       = "VirtualNetworkGateway"

  depends_on = [module.vpn]
}

resource "azurerm_subnet_route_table_association" "procesamiento" {
  subnet_id      = module.network.processing_subnet_id
  route_table_id = azurerm_route_table.procesamiento.id
}

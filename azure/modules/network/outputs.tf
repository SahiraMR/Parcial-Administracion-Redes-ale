output "resource_group_name" {
  value = azurerm_resource_group.principal.name
}

output "vnet_id" {
  value = azurerm_virtual_network.principal.id
}

output "vnet_name" {
  value = azurerm_virtual_network.principal.name
}

output "gateway_subnet_id" {
  value = azurerm_subnet.gateway.id
}

output "processing_subnet_id" {
  value = azurerm_subnet.procesamiento.id
}

output "database_subnet_id" {
  value = azurerm_subnet.almacenamiento.id
}

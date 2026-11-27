output "processing_nsg_id" {
  value = azurerm_network_security_group.procesamiento.id
}

output "database_nsg_id" {
  value = azurerm_network_security_group.almacenamiento.id
}

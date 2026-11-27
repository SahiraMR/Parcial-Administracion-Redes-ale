output "server_id" {
  value = azurerm_postgresql_flexible_server.principal.id
}

output "server_fqdn" {
  value = azurerm_postgresql_flexible_server.principal.fqdn
}

output "database_name" {
  value = azurerm_postgresql_flexible_server_database.telemetria.name
}

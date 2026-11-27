output "network_watcher_name" {
  value = azurerm_network_watcher.principal.name
}

output "storage_account_name" {
  value = azurerm_storage_account.registros.name
}

output "workspace_id" {
  value = azurerm_log_analytics_workspace.principal.id
}

output "workspace_name" {
  value = azurerm_log_analytics_workspace.principal.name
}

module "observability" {
  source = "./modules/observability"

  location            = var.location
  resource_group_name = module.network.resource_group_name
  vnet_id             = module.network.vnet_id
}

output "network_watcher_name" {
  value = module.observability.network_watcher_name
}

output "flow_logs_storage" {
  value = module.observability.storage_account_name
}

output "log_analytics_workspace" {
  value = module.observability.workspace_name
}

module "observability" {
  source            = "./modules/observability"
  vpn_enabled       = var.azure_gateway_ip != null
  vpn_connection_id = module.vpn.vpn_connection_id
  vpc_id            = module.network.vpc_id
}

output "network_log_group" {
  value = module.observability.network_log_group
}

output "application_log_group" {
  value = module.observability.application_log_group
}

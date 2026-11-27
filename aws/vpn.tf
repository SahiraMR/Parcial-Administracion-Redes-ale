variable "azure_gateway_ip" {
  type     = string
  nullable = true
  default  = null
}

module "vpn" {
  source                 = "./modules/vpn"
  vpc_id                 = module.network.vpc_id
  private_route_table_id = module.network.private_route_table_ids["aplicacion"]
  azure_gateway_ip       = var.azure_gateway_ip
}

output "vpn_connection_id" {
  value = module.vpn.vpn_connection_id
}

output "tunnel1_public_ip" {
  value = module.vpn.tunnel1_public_ip
}

output "tunnel1_psk" {
  value     = module.vpn.tunnel1_psk
  sensitive = true
}

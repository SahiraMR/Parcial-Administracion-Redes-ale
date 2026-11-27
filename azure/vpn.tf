module "vpn" {
  source              = "./modules/vpn"
  location            = var.location
  resource_group_name = module.network.resource_group_name
  gateway_subnet_id   = module.network.gateway_subnet_id
}

output "vpn_gateway_id" {
  value = module.vpn.gateway_id
}

output "vpn_public_ip" {
  value = module.vpn.public_ip
}

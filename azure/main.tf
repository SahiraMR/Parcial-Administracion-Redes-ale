module "network" {
  source    = "./modules/network"
  location  = var.location
  vnet_cidr = var.vnet_cidr
  subnets   = var.subnets
}

module "security" {
  source               = "./modules/security"
  location             = var.location
  resource_group_name  = module.network.resource_group_name
  processing_subnet_id = module.network.processing_subnet_id
  database_subnet_id   = module.network.database_subnet_id
}

module "compute" {
  source               = "./modules/compute"
  location             = var.location
  resource_group_name  = module.network.resource_group_name
  processing_subnet_id = module.network.processing_subnet_id
  ssh_public_key       = file(pathexpand("~/.ssh/parcial-redes.pub"))

  depends_on = [module.security]
}

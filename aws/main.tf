module "network" {
  source   = "./modules/network"
  vpc_cidr = var.vpc_cidr
  subnets  = var.subnets
}

module "security" {
  source = "./modules/security"
  vpc_id = module.network.vpc_id
}

module "compute" {
  depends_on             = [module.observability]
  source                 = "./modules/compute"
  subnet_ids             = module.network.subnet_ids
  frontera_sg_id         = module.security.frontera_sg_id
  aplicacion_sg_id       = module.security.aplicacion_sg_id
  private_route_table_id = module.network.private_route_table_ids["aplicacion"]
}

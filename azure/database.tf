variable "postgresql_server_name" {
  type = string
}

variable "database_password" {
  type      = string
  sensitive = true
}

module "database" {
  source = "./modules/database"

  location            = var.location
  resource_group_name = module.network.resource_group_name
  vnet_id             = module.network.vnet_id
  database_subnet_id  = module.network.database_subnet_id

  server_name       = var.postgresql_server_name
  database_password = var.database_password

  depends_on = [module.security]
}

output "postgresql_fqdn" {
  value = module.database.server_fqdn
}

output "database_name" {
  value = module.database.database_name
}

output "vpc_id" {
  value = module.network.vpc_id
}

output "subnet_ids" {
  value = module.network.subnet_ids
}

output "private_route_table_ids" {
  value = module.network.private_route_table_ids
}

output "frontera_public_ip" {
  value = module.compute.frontera_public_ip
}

output "frontera_instance_id" {
  value = module.compute.frontera_id
}

output "reenvio_instance_id" {
  value = module.compute.reenvio_id
}

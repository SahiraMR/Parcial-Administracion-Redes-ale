output "resource_group_name" {
  value = module.network.resource_group_name
}

output "vnet_id" {
  value = module.network.vnet_id
}

output "subnet_ids" {
  value = {
    gateway        = module.network.gateway_subnet_id
    procesamiento  = module.network.processing_subnet_id
    almacenamiento = module.network.database_subnet_id
  }
}

output "processing_vm_id" {
  value = module.compute.vm_id
}

output "processing_private_ip" {
  value = module.compute.private_ip
}

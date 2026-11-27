output "vm_id" {
  value = azurerm_linux_virtual_machine.procesamiento.id
}

output "vm_name" {
  value = azurerm_linux_virtual_machine.procesamiento.name
}

output "private_ip" {
  value = azurerm_network_interface.procesamiento.private_ip_address
}

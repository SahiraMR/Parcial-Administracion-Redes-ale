output "gateway_id" {
  value = azurerm_virtual_network_gateway.principal.id
}

output "public_ip" {
  value = azurerm_public_ip.vpn.ip_address
}

output "vpn_gateway_id" {
  value = aws_vpn_gateway.principal.id
}

output "vpn_connection_id" {
  value = try(aws_vpn_connection.azure[0].id, null)
}

output "tunnel1_public_ip" {
  value = try(
    aws_vpn_connection.azure[0].tunnel1_address,
    null
  )
}

output "tunnel1_psk" {
  value = try(
    aws_vpn_connection.azure[0].tunnel1_preshared_key,
    null
  )

  sensitive = true
}

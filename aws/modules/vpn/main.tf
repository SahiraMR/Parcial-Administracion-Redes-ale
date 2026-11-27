resource "aws_vpn_gateway" "principal" {
  vpc_id = var.vpc_id

  tags = {
    Name = "vgw-parcial-aws"
  }
}

resource "aws_customer_gateway" "azure" {
  count = var.azure_gateway_ip != null ? 1 : 0

  bgp_asn    = 65000
  ip_address = var.azure_gateway_ip
  type       = "ipsec.1"

  tags = {
    Name = "cgw-azure"
  }
}

resource "aws_vpn_connection" "azure" {
  count = var.azure_gateway_ip != null ? 1 : 0

  vpn_gateway_id      = aws_vpn_gateway.principal.id
  customer_gateway_id = aws_customer_gateway.azure[0].id
  type                = "ipsec.1"
  static_routes_only  = true

  tunnel1_inside_cidr = "169.254.100.0/30"
  tunnel2_inside_cidr = "169.254.100.4/30"

  tunnel1_ike_versions = ["ikev2"]
  tunnel2_ike_versions = ["ikev2"]

  tunnel1_phase1_encryption_algorithms = ["AES256"]
  tunnel1_phase2_encryption_algorithms = ["AES256"]
  tunnel1_phase1_integrity_algorithms  = ["SHA2-256"]
  tunnel1_phase2_integrity_algorithms  = ["SHA2-256"]
  tunnel1_phase1_dh_group_numbers      = [14]
  tunnel1_phase2_dh_group_numbers      = [14]

  tunnel1_phase1_lifetime_seconds = 28800
  tunnel1_phase2_lifetime_seconds = 3600

  tags = {
    Name = "vpn-aws-azure"
  }
}

resource "aws_vpn_connection_route" "azure" {
  count = var.azure_gateway_ip != null ? 1 : 0

  destination_cidr_block = "172.16.16.32/27"
  vpn_connection_id      = aws_vpn_connection.azure[0].id
}

resource "aws_route" "azure" {
  count = var.azure_gateway_ip != null ? 1 : 0

  route_table_id         = var.private_route_table_id
  destination_cidr_block = "172.16.16.32/27"
  gateway_id             = aws_vpn_gateway.principal.id

  depends_on = [aws_vpn_connection_route.azure]
}

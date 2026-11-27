variable "aws_tunnel_public_ip" {
  type     = string
  nullable = true
  default  = null
}

variable "vpn_shared_key" {
  type      = string
  sensitive = true
  nullable  = true
  default   = null
}

resource "azurerm_local_network_gateway" "aws" {
  count = var.aws_tunnel_public_ip != null ? 1 : 0

  name                = "lng-aws-parcial"
  location            = var.location
  resource_group_name = module.network.resource_group_name

  gateway_address = var.aws_tunnel_public_ip
  address_space   = ["172.16.0.32/27"]

  tags = {
    Project   = "Parcial-Redes"
    ManagedBy = "Terraform"
  }
}

resource "azurerm_virtual_network_gateway_connection" "aws" {
  count = var.aws_tunnel_public_ip != null ? 1 : 0

  name                = "conexion-azure-aws"
  location            = var.location
  resource_group_name = module.network.resource_group_name

  type                       = "IPsec"
  virtual_network_gateway_id = module.vpn.gateway_id
  local_network_gateway_id   = azurerm_local_network_gateway.aws[0].id

  shared_key          = var.vpn_shared_key
  connection_protocol = "IKEv2"
  bgp_enabled         = false

  ipsec_policy {
    dh_group         = "DHGroup14"
    ike_encryption   = "AES256"
    ike_integrity    = "SHA256"
    ipsec_encryption = "AES256"
    ipsec_integrity  = "SHA256"
    pfs_group        = "PFS2048"
    sa_lifetime      = 3600
    sa_datasize      = 102400000
  }

  tags = {
    Project   = "Parcial-Redes"
    ManagedBy = "Terraform"
  }

  lifecycle {
    precondition {
      condition     = var.vpn_shared_key != null
      error_message = "Se requiere la clave compartida de la VPN."
    }
  }
}

output "vpn_connection_name" {
  value = try(
    azurerm_virtual_network_gateway_connection.aws[0].name,
    null
  )
}

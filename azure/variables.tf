variable "location" {
  type    = string
  default = "northcentralus"
}

variable "vnet_cidr" {
  type    = string
  default = "172.16.16.0/20"
}

variable "subnets" {
  type = map(string)

  default = {
    GatewaySubnet  = "172.16.16.0/27"
    procesamiento  = "172.16.16.32/27"
    almacenamiento = "172.16.16.64/27"
  }
}

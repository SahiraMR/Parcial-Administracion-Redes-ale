variable "vpc_id" {
  type = string
}

variable "private_route_table_id" {
  type = string
}

variable "azure_gateway_ip" {
  type     = string
  nullable = true
  default  = null
}

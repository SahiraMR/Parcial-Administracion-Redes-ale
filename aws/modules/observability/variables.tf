variable "vpc_id" {
  type = string
}

variable "vpn_connection_id" {
  type     = string
  default  = null
  nullable = true
}

variable "vpn_enabled" {
  type    = bool
  default = false
}

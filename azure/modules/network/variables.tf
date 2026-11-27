variable "location" {
  type = string
}

variable "vnet_cidr" {
  type = string
}

variable "subnets" {
  type = map(string)
}

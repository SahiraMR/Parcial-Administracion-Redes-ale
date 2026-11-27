variable "region" {
  type    = string
  default = "us-east-1"
}

variable "vpc_cidr" {
  type    = string
  default = "172.16.0.0/20"
}

variable "subnets" {
  type = map(string)

  default = {
    frontera   = "172.16.0.0/27"
    aplicacion = "172.16.0.32/27"
    gestion    = "172.16.0.64/27"
  }
}

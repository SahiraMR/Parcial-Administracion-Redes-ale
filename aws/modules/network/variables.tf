variable "vpc_cidr" {
  type = string
}

variable "subnets" {
  type = map(string)
}

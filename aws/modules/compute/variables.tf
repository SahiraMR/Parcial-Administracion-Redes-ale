variable "subnet_ids" {
  type = map(string)
}

variable "frontera_sg_id" {
  type = string
}

variable "aplicacion_sg_id" {
  type = string
}

variable "private_route_table_id" {
  type = string
}

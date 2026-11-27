resource "aws_security_group" "frontera" {
  name        = "frontera-parcial-sg"
  description = "Recepcion HTTPS y salida NAT controlada"
  vpc_id      = var.vpc_id

  tags = {
    Name = "sg-frontera"
  }
}

resource "aws_security_group" "aplicacion" {
  name        = "aplicacion-parcial-sg"
  description = "Reenvio privado de eventos"
  vpc_id      = var.vpc_id

  tags = {
    Name = "sg-aplicacion"
  }
}

resource "aws_vpc_security_group_ingress_rule" "https_publico" {
  security_group_id = aws_security_group.frontera.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

resource "aws_vpc_security_group_ingress_rule" "aplicacion" {
  security_group_id = aws_security_group.aplicacion.id
  cidr_ipv4         = "172.16.0.10/32"
  ip_protocol       = "tcp"
  from_port         = 8080
  to_port           = 8080
}

resource "aws_vpc_security_group_ingress_rule" "nat" {
  for_each = toset(["80", "443"])

  security_group_id = aws_security_group.frontera.id
  cidr_ipv4         = "172.16.0.40/32"
  ip_protocol       = "tcp"
  from_port         = tonumber(each.value)
  to_port           = tonumber(each.value)
}

resource "aws_vpc_security_group_egress_rule" "frontera_aplicacion" {
  security_group_id = aws_security_group.frontera.id
  cidr_ipv4         = "172.16.0.40/32"
  ip_protocol       = "tcp"
  from_port         = 8080
  to_port           = 8080
}

resource "aws_vpc_security_group_egress_rule" "frontera_web" {
  for_each = toset(["80", "443"])

  security_group_id = aws_security_group.frontera.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = tonumber(each.value)
  to_port           = tonumber(each.value)
}

resource "aws_vpc_security_group_egress_rule" "aplicacion_web" {
  for_each = toset(["80", "443"])

  security_group_id = aws_security_group.aplicacion.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = tonumber(each.value)
  to_port           = tonumber(each.value)
}

resource "aws_vpc_security_group_egress_rule" "azure" {
  security_group_id = aws_security_group.aplicacion.id
  cidr_ipv4         = "172.16.16.40/32"
  ip_protocol       = "tcp"
  from_port         = 8080
  to_port           = 8080
}

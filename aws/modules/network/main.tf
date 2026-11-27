resource "aws_vpc" "principal" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "vpc-parcial-aws"
  }
}

resource "aws_subnet" "subredes" {
  for_each = var.subnets

  vpc_id                  = aws_vpc.principal.id
  cidr_block              = each.value
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = false

  tags = {
    Name = "subnet-${each.key}"
  }
}

resource "aws_internet_gateway" "principal" {
  vpc_id = aws_vpc.principal.id

  tags = {
    Name = "igw-parcial"
  }
}

resource "aws_route_table" "publica" {
  vpc_id = aws_vpc.principal.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.principal.id
  }

  tags = {
    Name = "rt-frontera-publica"
  }
}

resource "aws_route_table" "privadas" {
  for_each = toset(["aplicacion", "gestion"])

  vpc_id = aws_vpc.principal.id

  tags = {
    Name = "rt-${each.key}-privada"
  }
}

resource "aws_route_table_association" "publica" {
  subnet_id      = aws_subnet.subredes["frontera"].id
  route_table_id = aws_route_table.publica.id
}

resource "aws_route_table_association" "privadas" {
  for_each = aws_route_table.privadas

  subnet_id      = aws_subnet.subredes[each.key].id
  route_table_id = each.value.id
}

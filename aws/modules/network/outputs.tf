output "vpc_id" {
  value = aws_vpc.principal.id
}

output "subnet_ids" {
  value = {
    for nombre, subnet in aws_subnet.subredes :
    nombre => subnet.id
  }
}

output "private_route_table_ids" {
  value = {
    for nombre, tabla in aws_route_table.privadas :
    nombre => tabla.id
  }
}

output "public_route_table_id" {
  value = aws_route_table.publica.id
}

output "internet_gateway_id" {
  value = aws_internet_gateway.principal.id
}

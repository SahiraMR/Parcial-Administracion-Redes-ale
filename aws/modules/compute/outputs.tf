output "frontera_id" {
  value = aws_instance.frontera.id
}

output "frontera_public_ip" {
  value = aws_instance.frontera.public_ip
}

output "reenvio_id" {
  value = aws_instance.reenvio.id
}

output "reenvio_private_ip" {
  value = aws_instance.reenvio.private_ip
}

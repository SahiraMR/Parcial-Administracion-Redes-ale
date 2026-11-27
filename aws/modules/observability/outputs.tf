output "network_log_group" {
  value = aws_cloudwatch_log_group.red.name
}

output "application_log_group" {
  value = aws_cloudwatch_log_group.aplicaciones.name
}

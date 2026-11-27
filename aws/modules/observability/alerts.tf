resource "aws_cloudwatch_log_metric_filter" "errores" {
  name           = "errores-comunicacion"
  log_group_name = aws_cloudwatch_log_group.aplicaciones.name
  pattern        = "\"ERROR\""

  metric_transformation {
    name          = "ErroresComunicacion"
    namespace     = "ParcialRedes"
    value         = "1"
    default_value = "0"
  }
}

resource "aws_cloudwatch_log_metric_filter" "latencia" {
  name           = "latencia-multinube"
  log_group_name = aws_cloudwatch_log_group.aplicaciones.name
  pattern        = "{ $.tipo = \"latencia_multinube\" }"

  metric_transformation {
    name      = "LatenciaMultinube"
    namespace = "ParcialRedes"
    value     = "$.latencia_ms"
    unit      = "Milliseconds"
  }
}

resource "aws_cloudwatch_metric_alarm" "errores" {
  alarm_name          = "parcial-errores-comunicacion"
  alarm_description   = "Revisar el reenviador, la VPN y el motor de Azure."
  namespace           = "ParcialRedes"
  metric_name         = "ErroresComunicacion"
  statistic           = "Sum"
  period              = 60
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
}

resource "aws_cloudwatch_metric_alarm" "vpn" {
  count = var.vpn_enabled ? 1 : 0

  alarm_name          = "parcial-vpn-desconectada"
  alarm_description   = "Revisar el estado y la configuracion del tunel VPN."
  namespace           = "AWS/VPN"
  metric_name         = "TunnelState"
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 2
  threshold           = 1
  comparison_operator = "LessThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    VpnId = var.vpn_connection_id
  }
}

resource "aws_cloudwatch_log_group" "red" {
  name              = "/parcial-redes/aws/flow-logs"
  retention_in_days = 1
}

resource "aws_cloudwatch_log_group" "aplicaciones" {
  name              = "/parcial-redes/aws/aplicaciones"
  retention_in_days = 1
}

resource "aws_iam_role" "flow_logs" {
  name = "parcial-redes-flow-logs"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "vpc-flow-logs.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "flow_logs" {
  name = "publicar-registros-red"
  role = aws_iam_role.flow_logs.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "${aws_cloudwatch_log_group.red.arn}:*"
      },
      {
        Effect   = "Allow"
        Action   = ["logs:DescribeLogGroups"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_flow_log" "principal" {
  vpc_id                   = var.vpc_id
  traffic_type             = "ALL"
  log_destination_type     = "cloud-watch-logs"
  log_destination          = aws_cloudwatch_log_group.red.arn
  iam_role_arn             = aws_iam_role.flow_logs.arn
  max_aggregation_interval = 60

  depends_on = [
    aws_iam_role_policy.flow_logs
  ]

  tags = {
    Name = "flow-logs-parcial"
  }
}

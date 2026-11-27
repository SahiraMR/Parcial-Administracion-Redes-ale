data "aws_ssm_parameter" "ubuntu" {
  name = "/aws/service/canonical/ubuntu/server/22.04/stable/current/amd64/hvm/ebs-gp2/ami-id"
}

resource "aws_iam_role" "ec2" {
  name = "parcial-redes-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2" {
  name = "parcial-redes-ec2-profile"
  role = aws_iam_role.ec2.name
}

resource "aws_instance" "frontera" {
  ami                         = "ami-012cadcb0ec2f554f"
  instance_type               = "t3.micro"
  subnet_id                   = var.subnet_ids["frontera"]
  private_ip                  = "172.16.0.10"
  associate_public_ip_address = true
  source_dest_check           = false

  vpc_security_group_ids = [var.frontera_sg_id]
  iam_instance_profile   = aws_iam_instance_profile.ec2.name

  metadata_options {
    http_tokens = "required"
  }

  credit_specification {
    cpu_credits = "standard"
  }

  root_block_device {
    volume_size           = 8
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  user_data = templatefile("${path.module}/bootstrap.sh.tftpl", {
    nat_script          = file("${path.module}/nat.sh")
    app_base64          = filebase64("${path.module}/app/colector.py")
    requirements_base64 = filebase64("${path.module}/app/requirements.txt")
    servicio            = "colector"
    puerto              = 443
    tls_args            = "--ssl-keyfile /opt/telemetria/tls/server.key --ssl-certfile /opt/telemetria/tls/server.crt"
  })

  tags = {
    Name = "ec2-frontera"
  }
}

resource "aws_route" "nat_privada" {
  route_table_id         = var.private_route_table_id
  destination_cidr_block = "0.0.0.0/0"
  network_interface_id   = aws_instance.frontera.primary_network_interface_id
}

resource "aws_instance" "reenvio" {
  user_data = templatefile("${path.module}/bootstrap.sh.tftpl", {
    nat_script          = ""
    app_base64          = filebase64("${path.module}/app/reenvio.py")
    requirements_base64 = filebase64("${path.module}/app/requirements.txt")
    servicio            = "reenvio"
    puerto              = 8080
    tls_args            = ""
  })

  ami                         = "ami-012cadcb0ec2f554f"
  instance_type               = "t3.micro"
  subnet_id                   = var.subnet_ids["aplicacion"]
  private_ip                  = "172.16.0.40"
  associate_public_ip_address = false

  vpc_security_group_ids = [var.aplicacion_sg_id]
  iam_instance_profile   = aws_iam_instance_profile.ec2.name

  metadata_options {
    http_tokens = "required"
  }

  credit_specification {
    cpu_credits = "standard"
  }

  root_block_device {
    volume_size           = 8
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  depends_on = [aws_route.nat_privada]

  tags = {
    Name = "ec2-reenvio"
  }
}

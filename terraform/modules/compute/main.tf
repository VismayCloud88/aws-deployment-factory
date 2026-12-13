# Dynamic latest AMI lookups (zero hardcoded AMI IDs)
data "aws_ssm_parameter" "ubuntu_ami" {
  name = "/aws/service/canonical/ubuntu/server/22.04/stable/current/amd64/hvm/ebs-gp2/ami-id"
}

data "aws_ssm_parameter" "windows_ami" {
  name = "/aws/service/ami-windows-latest/Windows_Server-2022-English-Full-Base"
}

# Least-Privilege IAM Role for SSM Management & Patching
resource "aws_iam_role" "ec2_ssm_role" {
  name = "${var.customer_name}-ec2-ssm-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ec2_ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.customer_name}-ec2-profile"
  role = aws_iam_role.ec2_ssm_role.name
}

# Public Application Load Balancer
resource "aws_lb" "app_alb" {
  name               = "${var.customer_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_sg_id]
  subnets            = var.public_subnet_ids
}

resource "aws_lb_target_group" "app_tg" {
  name     = "${var.customer_name}-tg"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  health_check {
    path = "/health"
    port = "8080"
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app_alb.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_tg.arn
  }
}

# Private Linux Middleware / App Node
resource "aws_instance" "linux_app" {
  ami                    = data.aws_ssm_parameter.ubuntu_ami.value
  instance_type          = "t3.micro"
  subnet_id              = var.app_subnet_ids[0]
  vpc_security_group_ids = [var.app_sg_id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_profile.name
  tags                   = { Name = "${var.customer_name}-linux-middleware", OS = "Ubuntu-22.04" }
}

resource "aws_lb_target_group_attachment" "linux_attach" {
  target_group_arn = aws_lb_target_group.app_tg.arn
  target_id        = aws_instance.linux_app.id
  port             = 8080
}

# Private Windows Enterprise / ERP App Node
resource "aws_instance" "windows_app" {
  ami                    = data.aws_ssm_parameter.windows_ami.value
  instance_type          = "t3.small"
  subnet_id              = var.app_subnet_ids[1]
  vpc_security_group_ids = [var.app_sg_id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_profile.name
  tags                   = { Name = "${var.customer_name}-windows-erp-app", OS = "Windows-2022" }
}

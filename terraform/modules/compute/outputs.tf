output "alb_dns_name"        { value = aws_lb.app_alb.dns_name }
output "alb_arn_suffix"      { value = aws_lb.app_alb.arn_suffix }
output "linux_instance_id"   { value = aws_instance.linux_app.id }
output "windows_instance_id" { value = aws_instance.windows_app.id }
output "ec2_role_name"       { value = aws_iam_role.ec2_ssm_role.name }

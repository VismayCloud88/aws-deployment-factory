output "db_identifier"    { value = aws_db_instance.prod_db.identifier }
output "db_endpoint"      { value = aws_db_instance.prod_db.endpoint }
output "secret_arn"       { value = aws_secretsmanager_secret.db_secret.arn }
output "backup_plan_name" { value = aws_backup_plan.daily_dr_plan.name }

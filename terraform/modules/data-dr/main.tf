resource "aws_db_subnet_group" "db_subnets" {
  name       = "${var.customer_name}-db-subnet-group"
  subnet_ids = var.db_subnet_ids
}

# Generate & store DB password securely (never hardcoded)
resource "random_password" "db_pass" {
  length           = 20
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "aws_secretsmanager_secret" "db_secret" {
  name                    = "${var.customer_name}/prod/rds-credentials"
  recovery_window_in_days = 7
}

resource "aws_secretsmanager_secret_version" "db_secret_val" {
  secret_id = aws_secretsmanager_secret.db_secret.id
  secret_string = jsonencode({
    username = "dbadmin"
    password = random_password.db_pass.result
  })
}

# Multi-AZ Encrypted Production Database
resource "aws_db_instance" "prod_db" {
  identifier             = "${var.customer_name}-prod-db"
  engine                 = "postgres"
  engine_version         = "15"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  storage_encrypted      = true
  multi_az               = true
  db_name                = "enterpriseapp"
  username               = "dbadmin"
  password               = random_password.db_pass.result
  db_subnet_group_name   = aws_db_subnet_group.db_subnets.name
  vpc_security_group_ids = [var.db_sg_id]
  backup_retention_period = 7
  skip_final_snapshot    = true
  tags                   = { Name = "${var.customer_name}-prod-db", BackupTier = "Gold" }
}

# Centralized AWS Backup Vault & Policy
resource "aws_backup_vault" "dr_vault" {
  name = "${var.customer_name}-dr-vault"
}

resource "aws_backup_plan" "daily_dr_plan" {
  name = "${var.customer_name}-daily-backup-plan"
  rule {
    rule_name         = "daily-30day-retention"
    target_vault_name = aws_backup_vault.dr_vault.name
    schedule          = "cron(0 2 * * ? *)"
    lifecycle {
      delete_after = 30
    }
  }
}

resource "aws_iam_role" "backup_role" {
  name = "${var.customer_name}-aws-backup-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "backup.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "backup_policy" {
  role       = aws_iam_role.backup_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

resource "aws_backup_selection" "gold_tier" {
  iam_role_arn = aws_iam_role.backup_role.arn
  name         = "${var.customer_name}-gold-backup-selection"
  plan_id      = aws_backup_plan.daily_dr_plan.id
  selection_tag {
    type  = "STRINGEQUALS"
    key   = "BackupTier"
    value = "Gold"
  }
}

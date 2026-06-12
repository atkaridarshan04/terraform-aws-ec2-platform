resource "aws_secretsmanager_secret" "db_password" {
  name                    = "ha-rds/db-password"
  description             = "RDS master password for ha-rds-deployment"
  recovery_window_in_days = 0 # 0 = immediate delete (fine for dev); set 7–30 in prod

  tags = var.tags
}

resource "aws_secretsmanager_secret_version" "db_password" {
  secret_id     = aws_secretsmanager_secret.db_password.id
  secret_string = var.db_password
}

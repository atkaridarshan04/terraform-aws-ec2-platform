resource "aws_secretsmanager_secret" "db_password" {
  name                    = "${var.tags.Project}/${var.tags.Environment}/db-password"
  description             = "RDS master password for ${var.tags.Project}-${var.tags.Environment}"
  recovery_window_in_days = 0 # 0 = immediate delete (fine for dev); set 7–30 in prod

  tags = var.tags
}

resource "aws_secretsmanager_secret_version" "db_password" {
  secret_id     = aws_secretsmanager_secret.db_password.id
  secret_string = var.db_password
}

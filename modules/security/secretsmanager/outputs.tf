output "secret_arn" {
  description = "ARN of the DB password secret"
  value       = aws_secretsmanager_secret.db_password.arn
}

output "secret_name" {
  description = "Name of the DB password secret"
  value       = aws_secretsmanager_secret.db_password.name
}

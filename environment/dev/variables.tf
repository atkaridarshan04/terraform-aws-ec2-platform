variable "db_password" {
  description = "RDS master password — provide via terraform.tfvars or TF_VAR_db_password (never commit)"
  type        = string
  sensitive   = true
}

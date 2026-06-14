variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
}

variable "rds_instance_identifier" {
  description = "Unique identifier for the RDS instance"
  type        = string
}

variable "db_sg_id" {
  description = "Security group ID to attach to the RDS instance"
  type        = string
}

variable "database_subnet_group" {
  description = "Name of the DB subnet group to deploy the RDS instance into"
  type        = string
}

variable "db_password" {
  description = "RDS master password (sourced from Secrets Manager; never stored in state plaintext)"
  type        = string
  sensitive   = true
}

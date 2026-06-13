variable "tags" {
    description = "Tags to apply to all resources"
    type =  map(string)
}

variable "rds_instance_identifier" {
  description = "Name of RDS Instance"
  type        = string
}

variable "db_sg_id" {
    description = "DB Security Group ID"
    type = string
}

variable "database_subnet_group" {
    description = "Database Subnet Group"
    type = string
}

variable "db_password" {
  description = "RDS master password (sourced from Secrets Manager)"
  type        = string
  sensitive   = true
}
variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
}

variable "db_password" {
  description = "RDS master password to store in Secrets Manager"
  type        = string
  sensitive   = true
}

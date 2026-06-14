variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
}

variable "nginx_access_log_retention" {
  description = "Retention period in days for the nginx access log group"
  type        = number
  default     = 30
}

variable "nginx_error_log_retention" {
  description = "Retention period in days for the nginx error log group"
  type        = number
  default     = 90
}

variable "system_log_retention" {
  description = "Retention period in days for the EC2 system log group"
  type        = number
  default     = 90
}

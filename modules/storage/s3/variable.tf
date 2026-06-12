variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
}

variable "waf_log_bucket" {
  type        = string
  description = "S3 bucket for WAF logs (must start with 'aws-waf-logs-')"
}

variable "alb_log_bucket" {
  type        = string
  description = "S3 bucket for ALB logs"
}

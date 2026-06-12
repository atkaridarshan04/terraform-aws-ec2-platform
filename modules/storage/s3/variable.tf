variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
}

variable "alb_log_bucket" {
  type        = string
  description = "S3 bucket for ALB logs"
}

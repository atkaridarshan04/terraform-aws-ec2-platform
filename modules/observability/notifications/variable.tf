variable "alert_email_addresses" {
  description = "List of email addresses to subscribe to the critical alerts SNS topic"
  type        = list(string)
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
}

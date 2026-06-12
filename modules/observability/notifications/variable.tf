variable "alert_email_addresses" {
  description = "Email addresses to subscribe"
  type        = list(string)
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
}
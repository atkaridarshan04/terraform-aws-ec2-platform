variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
}

variable "azs" {
  type        = list(string)
  description = "Availability zones to create EFS mount targets in"
}

variable "efs_sg_id" {
  type        = string
  description = "Security group ID to attach to EFS mount targets"
}

variable "private_subnets" {
  type        = list(string)
  description = "Private subnets in which to create EFS mount targets"
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
}

variable "azs" {
  type        = list(string)
  description = "Availability Zones"
}

variable "efs_sg_id" {
  type        = string
  description = "Security Group ID for EFS mount targets"
}

variable "private_subnets" {
  type        = list(string)
  description = "Private subnetes where the ec2 instances will be placed in"
}
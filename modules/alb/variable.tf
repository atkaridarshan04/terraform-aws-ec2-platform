variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
}

variable "vpc_id" {
  type        = string
  description = "The ID of the VPC to attach the ALB to"
}

variable "public_subnets" {
  type        = list(string)
  description = "The public subnets to attach the ALB to"
}

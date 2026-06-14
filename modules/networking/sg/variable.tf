variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
}

variable "vpc_id" {
  description = "ID of the VPC in which to create security groups"
  type        = string
}

variable "alb_sg_id" {
  description = "Security group ID of the ALB; EC2 instances only accept traffic from it"
  type        = string
}

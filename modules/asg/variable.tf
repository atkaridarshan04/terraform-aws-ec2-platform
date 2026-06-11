variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
}

variable "private_subnets" {
  type        = list(string)
  description = "Private subnetes where the ec2 instances will be placed in"
}

variable "ami_id" {
  type        = string
  description = "EC2 Instance AMI ID"
}

variable "instance_type" {
  type        = string
  description = "EC2 Instance Type"
}

variable "sg_id" {
  type    = string
  default = "Security Group ID to attach to EC2"
}

variable "az" {
  type    = string
  default = "Availability Zone to place the"
}

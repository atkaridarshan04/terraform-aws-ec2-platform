variable "tags" {
    description = "Tags to apply to all resources"
    type =  map(string)
}

variable "public_subnets" {
  description = "Subnet ID where the EC2 instance will be deployed"
  type        = list(string)
}

variable "ami_id" {
  description = "The AMI ID to use for the instance. If null, the module will look up the latest AL2023 AMI via SSM."
  type        = string
}

variable "instance_type" {
  description = "EC2 Instance Type"
  type        = string
}

variable "availability_zone" {
  description = "Availability zone where the instance will be placed in"
  type        = list(string)
}

variable "sg_id" {
  description = "Security Group ID"
  type        = string
}

variable "key_name" {
  type = string
}

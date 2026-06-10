variable "vpc_cidr" {
  type    = string
  default = "CIDR Range of VPC"
}

variable "azs" {
  type        = list(string)
  description = "Availability Zones"
}

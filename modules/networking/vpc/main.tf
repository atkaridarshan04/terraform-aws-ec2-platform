module "vpc" {
  source = "terraform-aws-modules/vpc/aws"

  name = "${var.tags.Project}-${var.tags.Environment}-vpc"
  cidr = var.vpc_cidr

  azs              = var.azs
  public_subnets   = [for i in range(length(var.azs)) : cidrsubnet(var.vpc_cidr, 8, i)]
  private_subnets  = [for i in range(length(var.azs)) : cidrsubnet(var.vpc_cidr, 8, i + 10)]
  database_subnets = [for i in range(length(var.azs)) : cidrsubnet(var.vpc_cidr, 8, i + 6)]

  create_database_subnet_group = true

  enable_nat_gateway = true
  single_nat_gateway = var.tags.Environment == "dev" ? true : false # false for High Availability

  enable_vpn_gateway = false

  enable_dns_support   = true
  enable_dns_hostnames = true # Enable DNS hostnames for the VPC, # This enables output DNS names for EC2 instances

  tags = var.tags
}

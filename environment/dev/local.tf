locals {
  aws_region    = "ap-south-1"
  ami_id        = "ami-07a00cf47dbbc844c"
  instance_type = "t3.micro"
  vpc_cidr      = "10.0.0.0/16"
  azs           = ["ap-south-1a", "ap-south-1b"]

  tags = {
    Environment = "dev"
    Project     = "high-availability-infra"
    ManagedBy   = "Terraform"
    Owner       = "Darshan Atkari"
  }
}

data "aws_availability_zones" "available" {}

locals {

  domain_name   = "atkaridarshan.online"
  aws_region    = "ap-south-1"
  ami_id        = "ami-07a00cf47dbbc844c"
  instance_type = "t3.micro"
  vpc_cidr      = "10.0.0.0/16"
  azs           = slice(data.aws_availability_zones.available.names, 0, 2) # Use first 2 AZs

  dynamodb_table_name = "my-dynamodb-table"
  rds_db_identifier   = "postgres-db"

  alb_log_bucket = "my-alb-access-logs-dev-ap-south-1"
  waf_log_bucket = "aws-waf-logs-high-availability-infra-dev"

  email_addresses = ["atkaridarshan04@gmail.com", "darshan.atkari23@vit.edu"]

  tags = {
    Environment = "dev"
    Project     = "high-availability-infra"
    ManagedBy   = "Terraform"
    Owner       = "Darshan Atkari"
  }
}

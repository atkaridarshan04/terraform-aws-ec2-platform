data "aws_availability_zones" "available" {}

locals {

  # ── Identity ──────────────────────────────────────────────────────────────
  project     = "high-availability-infra"
  environment = "dev"
  aws_region  = "ap-south-1"

  # ── Domain ────────────────────────────────────────────────────────────────
  domain_name = "atkaridarshan.online"

  # ── Networking ────────────────────────────────────────────────────────────
  vpc_cidr = "10.0.0.0/16"
  azs      = slice(data.aws_availability_zones.available.names, 0, 2)

  # ── Compute ───────────────────────────────────────────────────────────────
  ami_id        = "ami-07a00cf47dbbc844c"
  instance_type = "t3.micro"

  # ASG capacity — override per environment as needed
  asg_min_size         = 1
  asg_max_size         = 4
  asg_desired_capacity = 2

  # ── Database ──────────────────────────────────────────────────────────────
  dynamodb_table_name = "${local.project}-${local.environment}-health-check"
  rds_db_identifier   = "${local.project}-${local.environment}-postgres"

  # ── Storage ───────────────────────────────────────────────────────────────
  alb_log_bucket = "${local.project}-alb-logs-${local.environment}-${local.aws_region}"
  waf_log_bucket = "aws-waf-logs-${local.project}-${local.environment}"

  # ── Observability ─────────────────────────────────────────────────────────
  # Log retention in days
  nginx_access_log_retention = 30
  nginx_error_log_retention  = 90
  system_log_retention       = 90

  email_addresses = ["atkaridarshan04@gmail.com", "darshan.atkari23@vit.edu"]

  # ── Tags ──────────────────────────────────────────────────────────────────
  tags = {
    Environment = local.environment
    Project     = local.project
    ManagedBy   = "Terraform"
    Owner       = "Darshan Atkari"
  }
}

# ── Networking ─────────────────────────────────────────────────────────────

module "route53" {
  source       = "../../modules/networking/route53"
  domain_name  = local.domain_name
  alb_dns_name = module.alb.alb_dns_name
  alb_zone_id  = module.alb.alb_zone_id
  tags         = local.tags
}

module "vpc" {
  source   = "../../modules/networking/vpc"
  vpc_cidr = local.vpc_cidr
  azs      = local.azs
  tags     = local.tags
}

module "sg" {
  source    = "../../modules/networking/sg"
  vpc_id    = module.vpc.vpc_id
  alb_sg_id = module.alb.security_group_id
  tags      = local.tags
}

# ── Security ────────────────────────────────────────────────────────────────
#
module "acm" {
  source          = "../../modules/security/acm"
  domain_name     = local.domain_name
  route53_zone_id = module.route53.zone_id
  tags            = local.tags
}

module "secrets" {
  source      = "../../modules/security/secretsmanager"
  db_password = var.db_password
  tags        = local.tags
}

module "iam" {
  source             = "../../modules/security/iam"
  db_secret_arn      = module.secrets.secret_arn
  dynamodb_table_arn = module.dynamodb.dynamodb_table_arn
  tags               = local.tags
}

module "ssm" {
  source = "../../modules/security/ssm"
  tags   = local.tags
}

module "waf" {
  source             = "../../modules/security/waf"
  name               = "${local.tags.Project}-${local.tags.Environment}"
  alb_arn            = module.alb.alb_arn
  waf_log_bucket_arn = module.s3.waf_log_bucket_arn
  tags               = local.tags

  depends_on = [module.alb, module.s3]
}

# ── Storage ─────────────────────────────────────────────────────────────────

module "s3" {
  source         = "../../modules/storage/s3"
  alb_log_bucket = local.alb_log_bucket
  waf_log_bucket = local.waf_log_bucket
  tags           = local.tags
}

module "efs" {
  source          = "../../modules/storage/efs"
  azs             = local.azs
  private_subnets = module.vpc.private_subnets
  efs_sg_id       = module.sg.efs_sg_id
  tags            = local.tags
}

# ── Compute ─────────────────────────────────────────────────────────────────

module "alb" {
  source              = "../../modules/compute/alb"
  acm_certificate_arn = module.acm.certificate_arn
  vpc_id              = module.vpc.vpc_id
  public_subnets      = module.vpc.public_subnets
  alb_log_bucket      = local.alb_log_bucket
  tags                = local.tags

  depends_on = [module.s3]
}

module "asg" {
  source                        = "../../modules/compute/asg"
  private_subnets               = module.vpc.private_subnets
  ami_id                        = local.ami_id
  instance_type                 = local.instance_type
  asg_min_size                  = local.asg_min_size
  asg_max_size                  = local.asg_max_size
  asg_desired_capacity          = local.asg_desired_capacity
  sg_id                         = module.sg.app_sg_id
  alb_target_groups             = module.alb.target_groups
  db_host                       = module.rds.db_instance_endpoint
  db_secret_name                = module.secrets.secret_name
  aws_region                    = local.aws_region
  dynamodb_table_name           = local.dynamodb_table_name
  ec2_iam_role_name             = module.iam.ec2_iam_role_name
  ec2_iam_instance_profile_name = module.iam.ec2_iam_instance_profile_name
  efs_id                        = module.efs.id

  tags = local.tags
}

# ── Database ─────────────────────────────────────────────────────────────────

module "rds" {
  source                  = "../../modules/database/rds"
  rds_instance_identifier = local.rds_db_identifier
  db_sg_id                = module.sg.db_sg_id
  database_subnet_group   = module.vpc.database_subnet_group
  db_password             = var.db_password
  tags                    = local.tags
}

module "dynamodb" {
  source              = "../../modules/database/dynamodb"
  dynamodb_table_name = local.dynamodb_table_name
  tags                = local.tags
}

# ── Observability ─────────────────────────────────────────────────────────────

module "logs" {
  source                     = "../../modules/observability/logs"
  nginx_access_log_retention = local.nginx_access_log_retention
  nginx_error_log_retention  = local.nginx_error_log_retention
  system_log_retention       = local.system_log_retention
  tags                       = local.tags
}

module "alarms" {
  source                  = "../../modules/observability/alarms"
  asg_name                = module.asg.autoscaling_group_name
  alb_arn_suffix          = module.alb.alb_arn_suffix
  tg_arn_suffix           = module.alb.target_groups["app"].arn_suffix
  rds_instance_identifier = local.rds_db_identifier
  dynamodb_table_name     = local.dynamodb_table_name
  sns_topic_arn           = module.sns.critical_alerts_topic_arn

  tags = local.tags

  depends_on = [module.sns]
}

module "sns" {
  source                = "../../modules/observability/notifications"
  alert_email_addresses = local.email_addresses
  tags                  = local.tags
}

module "dashboard" {
  source = "../../modules/observability/dashboard"

  asg_name                = module.asg.autoscaling_group_name
  alb_arn_suffix          = module.alb.alb_arn_suffix
  tg_arn_suffix           = module.alb.target_groups["app"].arn_suffix
  rds_instance_identifier = local.rds_db_identifier
  dynamodb_table_name     = local.dynamodb_table_name
  aws_region              = local.aws_region
  tags                    = local.tags
}

# ── Commented out ─────────────────────────────────────────────────────────────

# resource "aws_key_pair" "deployer" {
#   key_name   = "deployer-key"
#   public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQDQhriX/PBpttqQMmOytV4ixPmMmv+XhDXAh5h/kZmVKIxSkFMS2MBr4sIumkA4tu+kUxm8AxO1BZZAglPIKFeepm+gOF0H3ArkC6PTj6/L/bk9XfCFugIiHza9fzEDKBF0Sn2FsbG7G3beIJ+P7BXtqTjs7LfGYb+nKGFPUzQZkY6ukIU4wwt8d/QaK8EU45sfyPTz2J3SeiFpEtwvyqgWGbm9jEntP2j4qvQS/0+ejnJ+0lp+cfKmU1QNGiBkEGNHum8HZf7Bx/twm2i8r0pbw8y6XW7KZw6/phrGw/jhB3tIEVYyoOpgkDY2INjMiwjZLcIRX9rl8o21I+4sqp7B9Lcdty3Qm0IKHRlRLqYi0ElZR5oDJYKy6xRV0zW4shocEFEA+DA82VxquQ2bbyDx0Bi4Fk4VlGYkdUByzqMY/Vp1nbkChQldoEnA210np22cPqK6I8jVJhi5OAcqAgFZAq01zNS0/YUxx6Qje5zLJrlftZOzfnyBIA73rPwBmFnb3XuYW+Yeo9Eid066MhD9YElj5li0I07IuezKF4Xqpcbp2OvHZpIdI4UwaA3jRQfnWGYsv8jImVHC6dEVWc3i6CXTf6Br/zincUvm86XEvrD7dqW+jnGISd2QU7VGhIdwkM3RZQM5IkJaucaxT64DHBKkafvITlizn3mynOV1/Q== ubuntu@10-199-254-86"
#   tags = local.tags
# }

# module "ec2" {
#   source            = "../../modules/compute/ec2"
#   ami_id            = local.ami_id
#   instance_type     = local.instance_type
#   key_name          = aws_key_pair.deployer.key_name
#   availability_zone = module.vpc.azs
#   public_subnets    = module.vpc.public_subnets
#   sg_id             = module.sg.sg_id
#   tags              = local.tags
# }

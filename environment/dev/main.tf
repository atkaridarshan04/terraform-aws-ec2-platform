module "vpc" {
  source   = "../../modules/networking/vpc"
  vpc_cidr = local.vpc_cidr
  azs      = local.azs
  tags     = local.tags
}

module "sg" {
  source = "../../modules/networking/sg"
  vpc_id = module.vpc.vpc_id
  alb_sg_id = module.alb.security_group_id
  tags   = local.tags
}

module "asg" {
  source            = "../../modules/compute/asg"
  private_subnets   = module.vpc.private_subnets
  ami_id            = local.ami_id
  instance_type     = "t3.medium"
  sg_id             = module.sg.app_sg_id
  alb_target_groups = module.alb.target_groups
  db_host           = module.rds.db_instance_endpoint
  
  tags              = local.tags
}

module "alb" {
  source         = "../../modules/compute/alb"
  vpc_id         = module.vpc.vpc_id
  public_subnets = module.vpc.public_subnets
  tags           = local.tags
}

module "rds" {
    source = "../../modules/database/rds"
    db_sg_id = module.sg.db_sg_id
    database_subnet_group = module.vpc.database_subnet_group
    tags   = local.tags
}

# ------------------
# Key Pair
# ------------------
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

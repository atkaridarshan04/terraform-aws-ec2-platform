module "app_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "6.0.0"

  name        = "${var.tags.Project}-${var.tags.Environment}-app-sg"
  description = "Security group for ${var.tags.Project}-${var.tags.Environment} EC2 app instances"
  vpc_id      = var.vpc_id

  ingress_rules = {
    # https = {
    #   from_port   = 443
    #   ip_protocol = "tcp"
    #   cidr_ipv4   = "10.0.0.0/16"
    #   description = "HTTPS from internal"
    # }

    http = {
      from_port                    = 80
      to_port                      = 80
      ip_protocol                  = "tcp"
      referenced_security_group_id = var.alb_sg_id # only allow traffic from the ALB security group
      description                  = "HTTP from ALB Only"
    }

    # ssh = {
    #   from_port   = 22
    #   to_port     = 22
    #   ip_protocol = "tcp"
    #   cidr_ipv4   = "0.0.0.0/0"  # 0.0.0.0/0 means all IPs
    #   description = "SSH from Anywhere"
    # }

    self-all = {
      ip_protocol                  = "-1" # -1 means all protocols
      referenced_security_group_id = "self"
      description                  = "All traffic from members of this SG"
    }
  }

  egress_rules = {
    # Egress Output to Anywhere
    all = {
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

  tags = var.tags
}

# PostgreSQL Security Group
module "db_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "6.0.0"

  name        = "${var.tags.Project}-${var.tags.Environment}-postgres-sg"
  description = "PostgreSQL security group"
  vpc_id      = var.vpc_id

  ingress_rules = {
    postgres = {
      from_port                    = 5432
      to_port                      = 5432
      ip_protocol                  = "tcp"
      description                  = "PostgreSQL access from app security group only"
      referenced_security_group_id = module.app_sg.id # only allow traffic from the app security group
    }
  }

  egress_rules = {
    all = {
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

  tags = var.tags
}

module "efs_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "6.0.0"

  name        = "${var.tags.Project}-${var.tags.Environment}-efs-sg"
  description = "Security group for EFS mount targets"
  vpc_id      = var.vpc_id

  ingress_rules = {
    nfs = {
      from_port                    = 2049
      to_port                      = 2049
      ip_protocol                  = "tcp"
      description                  = "NFS from EC2 ASG"
      referenced_security_group_id = module.app_sg.id # only allow traffic from the app security group
    }
  }

  egress_rules = {
    all = {
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

  tags = var.tags
}

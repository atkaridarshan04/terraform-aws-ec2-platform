# nginx access logs — high volume, shorter retention
module "log_group_nginx_access" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/log-group"
  version = "~> 5.0"

  name              = "/aws/ec2/nginx/access"
  retention_in_days = var.nginx_access_log_retention

  tags = var.tags
}

# nginx error logs — lower volume, keep longer for incident debugging
module "log_group_nginx_error" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/log-group"
  version = "~> 5.0"

  name              = "/aws/ec2/nginx/error"
  retention_in_days = var.nginx_error_log_retention

  tags = var.tags
}

# OS system logs — keep longest, useful for security and OS-level issues
module "log_group_system" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/log-group"
  version = "~> 5.0"

  name              = "/aws/ec2/system"
  retention_in_days = var.system_log_retention

  tags = var.tags
}

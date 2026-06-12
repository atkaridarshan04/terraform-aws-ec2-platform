module "cloudwatch_agent_config" {
  source  = "terraform-aws-modules/ssm-parameter/aws"
  version = "~>2.1.0"

  name        = "/cloudwatch-agent/config"
  description = "CloudWatch agent configuration for EC2 instances"
  type        = "String"
  value       = file("${path.module}/cw_agent_config.json")

  tags = var.tags
}

output "ssm_parameter_name" {
  description = "SSM parameter name for the CloudWatch agent config"
  value       = module.cloudwatch_agent_config.ssm_parameter_name
}

output "ssm_parameter_arn" {
  description = "SSM parameter ARN for the CloudWatch agent config"
  value       = module.cloudwatch_agent_config.ssm_parameter_arn
}

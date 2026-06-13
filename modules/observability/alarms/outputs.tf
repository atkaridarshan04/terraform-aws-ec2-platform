output "alarm_cpu_high_arn" {
  description = "ARN of the EC2 CPU high alarm"
  value       = module.alarm_cpu_high.cloudwatch_metric_alarm_arn
}

output "alarm_mem_high_arn" {
  description = "ARN of the EC2 memory high alarm"
  value       = module.alarm_mem_high.cloudwatch_metric_alarm_arn
}

output "alarm_disk_high_arn" {
  description = "ARN of the EC2 disk high alarm"
  value       = module.alarm_disk_high.cloudwatch_metric_alarm_arn
}

output "alarm_unhealthy_hosts_arn" {
  description = "ARN of the ALB unhealthy hosts alarm"
  value       = module.alarm_unhealthy_hosts.cloudwatch_metric_alarm_arn
}

output "alarm_alb_5xx_arn" {
  description = "ARN of the ALB 5xx error alarm"
  value       = module.alarm_alb_5xx.cloudwatch_metric_alarm_arn
}

output "alarm_rds_connections_high_arn" {
  description = "ARN of the RDS high connection count alarm"
  value       = module.alarm_rds_connections_high.cloudwatch_metric_alarm_arn
}

output "alarm_rds_cpu_high_arn" {
  description = "ARN of the RDS CPU high alarm"
  value       = module.alarm_rds_cpu_high.cloudwatch_metric_alarm_arn
}

output "alarm_rds_free_storage_low_arn" {
  description = "ARN of the RDS low free storage alarm"
  value       = module.alarm_rds_free_storage_low.cloudwatch_metric_alarm_arn
}


output "alarm_dynamodb_read_throttles_arn" {
  description = "ARN of the DynamoDB read throttles alarm"
  value       = module.alarm_dynamodb_read_throttles.cloudwatch_metric_alarm_arn
}

output "alarm_dynamodb_write_throttles_arn" {
  description = "ARN of the DynamoDB write throttles alarm"
  value       = module.alarm_dynamodb_write_throttles.cloudwatch_metric_alarm_arn
}

output "alarm_dynamodb_user_errors_arn" {
  description = "ARN of the DynamoDB user errors alarm"
  value       = module.alarm_dynamodb_user_errors.cloudwatch_metric_alarm_arn
}

output "alarm_dynamodb_system_errors_arn" {
  description = "ARN of the DynamoDB system errors alarm"
  value       = module.alarm_dynamodb_system_errors.cloudwatch_metric_alarm_arn
}

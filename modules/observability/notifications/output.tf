output "critical_alerts_topic_arn" {
  description = "SNS topic ARN for critical alerts"
  value       = module.critical_alerts_topic.topic_arn
}

output "critical_alerts_topic_name" {
  description = "SNS topic name"
  value       = module.critical_alerts_topic.topic_name
}
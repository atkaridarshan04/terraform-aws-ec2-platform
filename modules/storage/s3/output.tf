output "waf_log_bucket_arn" {
  value       = module.s3_bucket_for_waf_logs.s3_bucket_arn
  description = "ARN of the WAF Log Bucket"
}

output "waf_log_bucket_name" {
  value       = module.s3_bucket_for_waf_logs.s3_bucket_id
  description = "Name of the WAF Log Bucket"
}

output "alb_log_bucket_name" {
  value = module.s3_bucket_for_alb_logs.s3_bucket_id
  description = "Name of the ALB Log Bucket"
}

output "alb_log_bucket_arn" {
  value = module.s3_bucket_for_alb_logs.s3_bucket_arn
  description = "ARN of the ALB Log Bucket"
}
# ------- Route53 ---------
output "name_servers" {
  description = "Route53 NS records — update these at your domain registrar"
  value       = module.route53.name_servers
}

# output "zone_id" {
#   description = "Route53 hosted zone ID"
#   value       = module.route53.zone_id
# }


# ---------- ALB -------------
output "alb_dns_name" {
  description = "The DNS name of the load balancer"
  value       = module.alb.alb_dns_name
}

# output "alb_arn" {
#   description = "ALB ARN"
#   value       = module.alb.alb_arn
# }

# output "alb_arn_suffix" {
#   description = "ALB ARN suffix for CloudWatch metrics"
#   value       = module.alb.alb_arn_suffix
# }

# output "alb_zone_id" {
#   description = "ALB hosted zone ID"
#   value       = module.alb.alb_zone_id
# }

# output "alb_sg_id" {
#   description = "Security group ID of the ALB"
#   value       = module.alb.security_group_id
# }

# output "target_groups" {
#   description = "Map of target groups created and their attributes"
#   value       = module.alb.target_groups
# }


# ----------- ASG -----------
output "asg_name" {
  description = "Auto Scaling Group name"
  value       = module.asg.autoscaling_group_name
}

output "launch_template_id" {
  description = "Launch Template ID"
  value       = module.asg.launch_template_id
}

# output "launch_template_latest_version" {
#   description = "Latest Launch Template version"
#   value       = module.asg.launch_template_latest_version
# }


# ---------- RDS ------------
output "db_instance_endpoint" {
  description = "RDS connection endpoint"
  value       = module.rds.db_instance_endpoint
}

# output "db_instance_address" {
#   description = "RDS instance address (hostname only)"
#   value       = module.rds.db_instance_address
# }

# output "db_instance_arn" {
#   description = "RDS instance ARN"
#   value       = module.rds.db_instance_arn
# }

# output "db_instance_availability_zone" {
#   description = "Availability zone of the RDS instance"
#   value       = module.rds.db_instance_availability_zone
# }

# output "db_instance_engine" {
#   description = "Database engine"
#   value       = module.rds.db_instance_engine
# }

# output "db_instance_engine_version_actual" {
#   description = "Running version of the database engine"
#   value       = module.rds.db_instance_engine_version_actual
# }


# ---------- ACM ----------
output "acm_certificate_arn" {
  description = "ACM certificate ARN"
  value       = module.acm.certificate_arn
}

output "acm_certificate_status" {
  description = "ACM certificate validation status"
  value       = module.acm.acm_certificate_status
}

# output "acm_validation_route53_record_fqdns" {
#   description = "FQDNs of the DNS validation records created in Route53"
#   value       = module.acm.acm_validation_route53_record_fqdns
# }


# ---------- WAF ----------
output "waf_web_acl_arn" {
  description = "ARN of the WAF Web ACL protecting the ALB"
  value       = module.waf.web_acl_arn
}


# ---------- SNS ----------
output "sns_critical_alerts_topic_arn" {
  description = "ARN of the SNS topic for critical infrastructure alerts"
  value       = module.sns.critical_alerts_topic_arn
}

# output "sns_critical_alerts_topic_name" {
#   description = "Name of the SNS topic for critical infrastructure alerts"
#   value       = module.sns.critical_alerts_topic_name
# }


# ---------- Dashboard ----------
output "dashboard_name" {
  description = "CloudWatch dashboard name"
  value       = module.dashboard.dashboard_name
}

# output "dashboard_arn" {
#   description = "CloudWatch dashboard ARN"
#   value       = module.dashboard.dashboard_arn
# }


# ---------- EFS ------------
output "efs_id" {
  description = "EFS filesystem ID (e.g. fs-ccfc0d65)"
  value       = module.efs.id
}

# output "efs_arn" {
#   description = "EFS filesystem ARN"
#   value       = module.efs.arn
# }

# output "mount_targets" {
#   description = "Map of EFS mount targets and their attributes"
#   value       = module.efs.mount_targets
# }

# output "access_points" {
#   description = "Map of EFS access points and their attributes"
#   value       = module.efs.access_points
# }


# ---------- IAM ------------
# output "ec2_iam_instance_profile_name" {
#   description = "IAM instance profile name attached to EC2 instances"
#   value       = module.iam.ec2_iam_instance_profile_name
# }

# output "ec2_iam_role_name" {
#   description = "IAM role name assigned to EC2 instances"
#   value       = module.iam.ec2_iam_role_name
# }


# ---------- VPC / SG -------------
# output "vpc_id" {
#   description = "VPC ID"
#   value       = module.vpc.vpc_id
# }

# output "public_subnets" {
#   description = "Public subnet IDs"
#   value       = module.vpc.public_subnets
# }

# output "private_subnets" {
#   description = "Private subnet IDs"
#   value       = module.vpc.private_subnets
# }

# output "database_subnet_group" {
#   description = "Database subnet group name"
#   value       = module.vpc.database_subnet_group
# }

# output "app_sg_id" {
#   description = "App EC2 security group ID"
#   value       = module.sg.app_sg_id
# }

# output "db_sg_id" {
#   description = "RDS security group ID"
#   value       = module.sg.db_sg_id
# }

# output "efs_sg_id" {
#   description = "EFS security group ID"
#   value       = module.sg.efs_sg_id
# }


# ---------- DynamoDB ------------
# output "dynamodb_table_arn" {
#   description = "DynamoDB table ARN"
#   value       = module.dynamodb.dynamodb_table_arn
# }

# output "dynamodb_table_replica_stream_arns" {
#   description = "Map of DynamoDB replica stream ARNs"
#   value       = module.dynamodb.dynamodb_table_replica_stream_arns
# }


# ---------- SSM ------------
# output "ssm_parameter_name" {
#   description = "SSM parameter name for the CloudWatch agent config"
#   value       = module.ssm.ssm_parameter_name
# }


# ---------- Logs ------------
# output "log_group_nginx_access_name" {
#   description = "CloudWatch log group for nginx access logs"
#   value       = module.logs.log_group_nginx_access_name
# }

# output "log_group_nginx_error_name" {
#   description = "CloudWatch log group for nginx error logs"
#   value       = module.logs.log_group_nginx_error_name
# }

# output "log_group_system_name" {
#   description = "CloudWatch log group for system logs"
#   value       = module.logs.log_group_system_name
# }


# ---------- S3 ------------
# output "alb_log_bucket" {
#   description = "ALB access log bucket name"
#   value       = module.s3.alb_log_bucket_name
# }


# ---------- Alarms ----------
# output "alarm_cpu_high_arn" {
#   description = "ARN of EC2 CPU high alarm"
#   value       = module.alarms.alarm_cpu_high_arn
# }

# output "alarm_mem_high_arn" {
#   description = "ARN of EC2 memory high alarm"
#   value       = module.alarms.alarm_mem_high_arn
# }

# output "alarm_disk_high_arn" {
#   description = "ARN of EC2 disk high alarm"
#   value       = module.alarms.alarm_disk_high_arn
# }

# output "alarm_unhealthy_hosts_arn" {
#   description = "ARN of ALB unhealthy hosts alarm"
#   value       = module.alarms.alarm_unhealthy_hosts_arn
# }

# output "alarm_alb_5xx_arn" {
#   description = "ARN of ALB 5xx error alarm"
#   value       = module.alarms.alarm_alb_5xx_arn
# }

# output "alarm_rds_connections_high_arn" {
#   description = "ARN of RDS connections high alarm"
#   value       = module.alarms.alarm_rds_connections_high_arn
# }

# output "alarm_rds_cpu_high_arn" {
#   description = "ARN of RDS CPU high alarm"
#   value       = module.alarms.alarm_rds_cpu_high_arn
# }

# output "alarm_rds_free_storage_low_arn" {
#   description = "ARN of RDS free storage low alarm"
#   value       = module.alarms.alarm_rds_free_storage_low_arn
# }

# output "alarm_dynamodb_read_throttles_arn" {
#   description = "ARN of DynamoDB read throttles alarm"
#   value       = module.alarms.alarm_dynamodb_read_throttles_arn
# }

# output "alarm_dynamodb_write_throttles_arn" {
#   description = "ARN of DynamoDB write throttles alarm"
#   value       = module.alarms.alarm_dynamodb_write_throttles_arn
# }

# output "alarm_dynamodb_user_errors_arn" {
#   description = "ARN of DynamoDB user errors alarm"
#   value       = module.alarms.alarm_dynamodb_user_errors_arn
# }

# output "alarm_dynamodb_system_errors_arn" {
#   description = "ARN of DynamoDB system errors alarm"
#   value       = module.alarms.alarm_dynamodb_system_errors_arn
# }


# ---------- EC2 (unused module) ------------
# output "key_pair_name" {
#   description = "Key pair name"
#   value       = aws_key_pair.deployer.key_name
# }

# output "ec2_instance_public_ip" {
#   description = "EC2 instance public IP"
#   value       = module.ec2.ec2_public_ip
# }

# output "ec2_private_ip" {
#   description = "EC2 instance private IP"
#   value       = module.ec2.ec2_private_ip
# }

# output "ec2_instance_id" {
#   description = "EC2 instance ID"
#   value       = module.ec2.ec2_instance_id
# }

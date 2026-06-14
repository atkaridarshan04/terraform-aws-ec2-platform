# ------- Route53 ---------
output "zone_id" {
  value = module.route53.zone_id
}

output "name_servers" {
  value = module.route53.name_servers
}


# ------- VPC -------------
output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "public_subnets" {
  description = "PUBLIC SUBNETS IDs"
  value       = module.vpc.public_subnets
}

output "private_subnets" {
  description = "PRIVATE SUBNET IDs"
  value       = module.vpc.private_subnets
}

output "database_subnet_group" {
  description = "Database Subnet Group"
  value       = module.vpc.database_subnet_group
}
output "app_sg_id" {
  description = "Security Group ID"
  value       = module.sg.app_sg_id
}


# ----------- ASG -----------
output "asg_name" {
  description = "Auto Scaling Group name"
  value       = module.asg.autoscaling_group_name
}

output "launch_template_id" {
  description = "Launch Template ID"
  value       = module.asg.launch_template_id
}

output "launch_template_latest_version" {
  description = "Latest Launch Template version"
  value       = module.asg.launch_template_latest_version
}


# ---------- ALB -------------
output "alb_arn" {
  description = "The ID and ARN of the load balancer we created"
  value       = module.alb.alb_arn
}

output "alb_arn_suffix" {
  description = "ARN suffix of our load balancer - can be used with CloudWatch"
  value       = module.alb.alb_arn_suffix
}

output "alb_dns_name" {
  description = "The DNS name of the load balancer"
  value       = module.alb.alb_dns_name
}

output "alb_zone_id" {
  description = "ALB Zone ID"
  value       = module.alb.alb_zone_id
}

output "alb_sg_id" {
  description = "Security group ID of ALB"
  value       = module.alb.security_group_id
}

# output "target_groups" {
#   description = "Map of target groups created and their attributes"
#   value       = module.alb.target_groups
# }


# ---------- SG -------------
output "app_security_group_id" {
  description = "ID of the security group"
  value       = module.sg.app_sg_id
}

output "db_sg_id" {
  description = "Postgres DB Security Group ID"
  value       = module.sg.db_sg_id
}

output "efs_sg_id" {
  description = "EFS Security Group ID"
  value       = module.sg.efs_sg_id
}


# ---------- RDS ------------
output "db_instance_address" {
  description = "The address of the RDS instance"
  value       = module.rds.db_instance_address
}

output "db_instance_arn" {
  description = "The ARN of the RDS instance"
  value       = module.rds.db_instance_arn
}

output "db_instance_availability_zone" {
  description = "The availability zone of the RDS instance"
  value       = module.rds.db_instance_availability_zone
}

output "db_instance_endpoint" {
  description = "The connection endpoint"
  value       = module.rds.db_instance_endpoint
}

output "db_instance_engine" {
  description = "The database engine"
  value       = module.rds.db_instance_engine
}

output "db_instance_engine_version_actual" {
  description = "The running version of the database"
  value       = module.rds.db_instance_engine_version_actual
}

# ---------- DynamoDB ------------
output "dynamodb_table_arn" {
  description = "ARN of the DynamoDB table"
  value       = module.dynamodb.dynamodb_table_arn
}

output "dynamodb_table_replica_stream_arns" {
  description = "Map of the Table replicas stream ARNs"
  value       = module.dynamodb.dynamodb_table_replica_stream_arns
}


# ---------- IAM ------------
output "ec2_iam_instance_profile_name" {
  description = "EC2 Role IAM instance profile name"
  value       = module.iam.ec2_iam_instance_profile_name
}

output "ec2_iam_role_name" {
  description = "EC2 Role IAM role name"
  value       = module.iam.ec2_iam_role_name
}

# ---------- WAF ----------
output "waf_web_acl_arn" {
  description = "ARN of the WAF Web ACL protecting the ALB"
  value       = module.waf.web_acl_arn
}

# ---------- ACM ----------
output "acm_certificate_arn" {
  description = "ACM Certificate ARN"
  value       = module.acm.certificate_arn
}

output "acm_certificate_status" {
  description = "Status of ACM Certificate"
  value       = module.acm.acm_certificate_status
}

output "acm_validation_route53_record_fqdns" {
  description = "Validation Route53 Record FQDNs"
  value       = module.acm.acm_validation_route53_record_fqdns
}

# ---------- SSM ------------
output "ssm_parameter_name" {
  description = "SSM parameter name for the CloudWatch agent config"
  value       = module.ssm.ssm_parameter_name
}


# ---------- Logs ------------
output "log_group_nginx_access_name" {
  value       = module.logs.log_group_nginx_access_name
  description = "Log group for Nginx Access Logs"
}

output "log_group_nginx_error_name" {
  value       = module.logs.log_group_nginx_error_name
  description = "Log group for Nginx Error Logs"
}

output "log_group_system_name" {
  value       = module.logs.log_group_system_name
  description = "Log group for system logs"
}

# ---------- S3 ------------
output "alb_log_bucket" {
  value       = module.s3.alb_log_bucket_name
  description = "ALB Log Bucket Name"
}

# ---------- EFS ------------
# File System

output "arn" {
  description = "Amazon Resource Name of the file system"
  value       = module.efs.arn
}

output "id" {
  description = "The ID that identifies the file system (e.g., `fs-ccfc0d65`)"
  value       = module.efs.id
}

# Mount Target(s)
# output "mount_targets" {
#   description = "Map of mount targets created and their attributes"
#   value       = module.efs.mount_targets
# }

# Access Point(s)
# output "access_points" {
#   description = "Map of access points created and their attributes"
#   value       = module.efs.access_points
# }


# ---------- Alarms ----------
output "alarm_cpu_high_arn" {
  description = "ARN of EC2 CPU high alarm"
  value       = module.alarms.alarm_cpu_high_arn
}

output "alarm_mem_high_arn" {
  description = "ARN of EC2 memory high alarm"
  value       = module.alarms.alarm_mem_high_arn
}

output "alarm_disk_high_arn" {
  description = "ARN of EC2 disk high alarm"
  value       = module.alarms.alarm_disk_high_arn
}

output "alarm_unhealthy_hosts_arn" {
  description = "ARN of ALB unhealthy hosts alarm"
  value       = module.alarms.alarm_unhealthy_hosts_arn
}

output "alarm_alb_5xx_arn" {
  description = "ARN of ALB 5xx error alarm"
  value       = module.alarms.alarm_alb_5xx_arn
}

output "alarm_rds_connections_high_arn" {
  description = "ARN of RDS connections high alarm"
  value       = module.alarms.alarm_rds_connections_high_arn
}

output "alarm_rds_cpu_high_arn" {
  description = "ARN of RDS CPU high alarm"
  value       = module.alarms.alarm_rds_cpu_high_arn
}

output "alarm_rds_free_storage_low_arn" {
  description = "ARN of RDS free storage low alarm"
  value       = module.alarms.alarm_rds_free_storage_low_arn
}

output "alarm_dynamodb_read_throttles_arn" {
  description = "ARN of DynamoDB read throttles alarm"
  value       = module.alarms.alarm_dynamodb_read_throttles_arn
}

output "alarm_dynamodb_write_throttles_arn" {
  description = "ARN of DynamoDB write throttles alarm"
  value       = module.alarms.alarm_dynamodb_write_throttles_arn
}

output "alarm_dynamodb_user_errors_arn" {
  description = "ARN of DynamoDB user errors alarm"
  value       = module.alarms.alarm_dynamodb_user_errors_arn
}

output "alarm_dynamodb_system_errors_arn" {
  description = "ARN of DynamoDB system errors alarm"
  value       = module.alarms.alarm_dynamodb_system_errors_arn
}

# ---------- Dashboard ----------
output "dashboard_name" {
  description = "Name of the CloudWatch dashboard"
  value       = module.dashboard.dashboard_name
}

output "dashboard_arn" {
  description = "ARN of the CloudWatch dashboard"
  value       = module.dashboard.dashboard_arn
}

# ---------- SNS ----------
output "sns_critical_alerts_topic_arn" {
  description = "ARN of the SNS topic for critical infrastructure alerts"
  value       = module.sns.critical_alerts_topic_arn
}

output "sns_critical_alerts_topic_name" {
  description = "Name of the SNS topic for critical infrastructure alerts"
  value       = module.sns.critical_alerts_topic_name
}


# ---------- EC2 ------------
# output "key_pari_name" {
#   description = "Key Pair Name"
#   value       = aws_key_pair.deployer.key_name
# }

# output "ec2_instance_public_ip" {
#   description = "Public IP Address of EC2 Instance"
#   value       = module.ec2.ec2_public_ip
# }

# output "ec2_private_ip" {
#   description = "Private IP Address of EC2 Instance"
#   value       = module.ec2.ec2_private_ip
# }

# output "ec2_instance_id" {
#   description = "EC2 Instance ID"
#   value       = module.ec2.ec2_instance_id
# }

# output "ec2_public_dns" {
#   description = "The public DNS name assigned to the instance. For EC2-VPC, this is only available if you've enabled DNS hostnames for your VPC"
#   value       = module.ec2.ec2_public_dns
# }

# output "ec2_private_dns" {
#   description = "The private DNS name assigned to the instance. For EC2-VPC, this is only available if you've enabled DNS hostnames for your VPC"
#   value       = module.ec2.ec2_private_dns
# }

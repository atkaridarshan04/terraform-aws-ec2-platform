variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
}

variable "private_subnets" {
  type        = list(string)
  description = "Private subnetes where the ec2 instances will be placed in"
}

variable "ami_id" {
  type        = string
  description = "EC2 Instance AMI ID"
}

variable "instance_type" {
  type        = string
  description = "EC2 Instance Type"
}

variable "sg_id" {
  type        = string
  description = "Security Group ID to attach to EC2"
}

# variable "alb_target_groups" {
#   type        = map(object({ arn = string }))
#   description = "ALB Target Group ARN to attach to ASG"
# }

# variable "db_host" {
#   type        = string
#   description = "RDS instance endpoint to inject into user_data as DB_HOST"
# }

# variable "db_secret_name" {
#   type        = string
#   description = "Secrets Manager secret name for the DB password"
# }

variable "aws_region" {
  type        = string
  description = "AWS region, passed to user_data for Secrets Manager API call"
}

variable "ec2_iam_instance_profile_name" {
  description = "EC2 Role IAM instance profile name"
  type        = string
}

variable "ec2_iam_role_name" {
  description = "EC2 Role IAM role name"
  type        = string
}

variable "dynamodb_table_name" {
  type        = string
  description = "DynamoDB table name, passed to user_data for connection test"
}

variable "efs_id" {
  description = "The ID that identifies the file system (e.g., `fs-ccfc0d65`)"
  type        = string
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
}

variable "private_subnets" {
  type        = list(string)
  description = "Private subnets where the EC2 instances will be placed"
}

variable "ami_id" {
  type        = string
  description = "AMI ID for EC2 launch template"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type (used in prod; dev always uses t3.micro)"
}

variable "asg_min_size" {
  type        = number
  description = "Minimum number of EC2 instances in the ASG"
  default     = 1
}

variable "asg_max_size" {
  type        = number
  description = "Maximum number of EC2 instances the ASG can scale out to"
  default     = 4
}

variable "asg_desired_capacity" {
  type        = number
  description = "Desired number of EC2 instances at steady state"
  default     = 2
}

variable "sg_id" {
  type        = string
  description = "Security group ID to attach to EC2 instances"
}

variable "alb_target_groups" {
  type        = map(object({ arn = string }))
  description = "Map of ALB target groups; the 'app' key is attached to the ASG"
}

variable "db_host" {
  type        = string
  description = "RDS instance endpoint passed to user_data as DB_HOST"
}

variable "db_secret_name" {
  type        = string
  description = "Secrets Manager secret name for the DB password"
}

variable "aws_region" {
  type        = string
  description = "AWS region; passed to user_data for Secrets Manager API calls"
}

variable "ec2_iam_instance_profile_name" {
  description = "IAM instance profile name to attach to launched EC2 instances"
  type        = string
}

variable "ec2_iam_role_name" {
  description = "IAM role name associated with the instance profile"
  type        = string
}

variable "dynamodb_table_name" {
  type        = string
  description = "DynamoDB table name passed to user_data for connection test"
}

variable "efs_id" {
  description = "EFS filesystem ID (e.g. fs-ccfc0d65) passed to user_data for mount"
  type        = string
}

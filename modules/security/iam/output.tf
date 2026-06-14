output "ec2_iam_instance_profile_name" {
  description = "Name of the IAM instance profile attached to EC2 instances"
  value       = module.ec2_iam_role.instance_profile_name
}

output "ec2_iam_role_name" {
  description = "Name of the IAM role assigned to EC2 instances"
  value       = module.ec2_iam_role.name
}

output "ec2_iam_instance_profile_arn" {
  description = "ARN of the IAM instance profile attached to EC2 instances"
  value       = module.ec2_iam_role.instance_profile_arn
}

output "ec2_iam_role_arn" {
  description = "ARN of the IAM role assigned to EC2 instances"
  value       = module.ec2_iam_role.arn
}

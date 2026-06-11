output "autoscaling_group_name" {
  description = "Auto Scaling Group name"
  value       = module.asg.autoscaling_group_name
}

output "autoscaling_group_arn" {
  description = "Auto Scaling Group ARN"
  value       = module.asg.autoscaling_group_arn
}

output "launch_template_id" {
  description = "Launch Template ID"
  value       = module.asg.launch_template_id
}   

output "launch_template_arn" {
  description = "Launch Template ARN"
  value       = module.asg.launch_template_arn
}

output "launch_template_latest_version" {
  description = "Latest Launch Template version"
  value       = module.asg.launch_template_latest_version
}

output "iam_role_name" {
  description = "EC2 IAM role name"
  value       = module.asg.iam_role_name
}

output "iam_instance_profile_name" {
  description = "Instance profile name"
  value       = module.asg.iam_instance_profile_unique
}
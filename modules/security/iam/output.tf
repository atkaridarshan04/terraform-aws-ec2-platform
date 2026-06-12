output "ec2_iam_instance_profile_name" {
    description = "EC2 Role IAM instance profile name"
    value = module.ec2_iam_role.instance_profile_name
}

output "ec2_iam_role_name" {
    description = "EC2 Role IAM role name"
    value = module.ec2_iam_role.name
}

output "ec2_iam_instance_profile_arn" {
    description = "EC2 Role IAM instance profile ARN"
    value = module.ec2_iam_role.instance_profile_arn
}

output "ec2_iam_role_arn" {
    description = "EC2 Role IAM role arn"
    value = module.ec2_iam_role.arn
}


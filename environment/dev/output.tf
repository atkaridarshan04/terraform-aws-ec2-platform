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

output "sg_id" {
  description = "Security Group ID"
  value       = module.sg.sg_id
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

output "iam_role_name" {
  description = "EC2 IAM role name"
  value       = module.asg.iam_role_name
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

# output "target_groups" {
#   description = "Map of target groups created and their attributes"
#   value       = module.alb.target_groups
# }

output "security_group_id" {
  description = "ID of the security group"
  value       = module.alb.security_group_id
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

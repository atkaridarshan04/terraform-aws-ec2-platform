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

output "key_pari_name" {
  description = "Key Pair Name"
  value       = aws_key_pair.deployer.key_name
}

output "ec2_instance_public_ip" {
  description = "Public IP Address of EC2 Instance"
  value       = module.ec2.ec2_public_ip
}

output "ec2_private_ip" {
  description = "Private IP Address of EC2 Instance"
  value       = module.ec2.ec2_private_ip
}

output "ec2_instance_id" {
  description = "EC2 Instance ID"
  value       = module.ec2.ec2_instance_id
}

output "ec2_public_dns" {
  description = "The public DNS name assigned to the instance. For EC2-VPC, this is only available if you've enabled DNS hostnames for your VPC"
  value       = module.ec2.ec2_public_dns
}

output "ec2_private_dns" {
  description = "The private DNS name assigned to the instance. For EC2-VPC, this is only available if you've enabled DNS hostnames for your VPC"
  value       = module.ec2.ec2_private_dns
}

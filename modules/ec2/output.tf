output "ec2_public_ip" {
    description = "Public IP Address of EC2 Instance"
    value = module.ec2_instance.public_ip
}

output "ec2_private_ip" {
  description = "Private IP Address of EC2 Instance"
  value       = module.ec2_instance.private_ip
}

output "ec2_instance_id" {
    description = "EC2 Instance ID"
    value = module.ec2_instance.id
}

output "ec2_public_dns" {
  description = "The public DNS name assigned to the instance. For EC2-VPC, this is only available if you've enabled DNS hostnames for your VPC"
  value       = module.ec2_instance.public_dns
}

output "ec2_private_dns" {
  description = "The private DNS name assigned to the instance. For EC2-VPC, this is only available if you've enabled DNS hostnames for your VPC"
  value       = module.ec2_instance.private_dns
}
module "ec2_instance" {
  source = "terraform-aws-modules/ec2-instance/aws"

  name = "single-instance"

  ami           = var.ami_id
  instance_type = var.instance_type

  availability_zone      = var.availability_zone[0]
  subnet_id              = var.public_subnets[0]
  vpc_security_group_ids = [var.sg_id] # Expects a list of SG IDs

  key_name    = var.key_name
  monitoring  = true

  user_data_base64 = filebase64("${path.module}/../../user_data.sh")
  
  # hibernation = true

  associate_public_ip_address = true  # Associate a public IP address with the instance

  tags = {
    Terraform   = "true"
    Environment = "dev"
  }
}

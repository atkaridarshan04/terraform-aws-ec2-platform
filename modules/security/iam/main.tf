module "ec2_iam_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role"
  version = "6.6.1"

  name                    = "${var.tags.Project}-${var.tags.Environment}-ec2-role"
  create_instance_profile = true

  trust_policy_permissions = {
    AllowEC2ToAssume = {
      actions = ["sts:AssumeRole"]
      principals = [{
        type        = "Service"
        identifiers = ["ec2.amazonaws.com"]
      }]
    }
  }

  policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore" # Required for SSM access
    CloudWatchAgentServerPolicy  = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"  # Gives Permissions for CloudWatch Agent
  }

  tags = var.tags
}

# Scoped inline policy — allows EC2 to fetch only the RDS DB password secret
resource "aws_iam_role_policy" "read_db_secret" {
  name = "read-db-secret"
  role = module.ec2_iam_role.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "secretsmanager:GetSecretValue"
      Resource = var.db_secret_arn
    }]
  })
}

# Scoped inline policy — allows EC2 to read/write DynamoDB table for health-check test
resource "aws_iam_role_policy" "dynamodb_health_check" {
  name = "dynamodb-health-check"
  role = module.ec2_iam_role.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "dynamodb:PutItem",
        "dynamodb:GetItem",
        "dynamodb:Scan"
      ]
      Resource = var.dynamodb_table_arn
    }]
  })
}

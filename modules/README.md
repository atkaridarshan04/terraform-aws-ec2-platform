# Modules

Reusable Terraform modules for the high-availability stack. Each module is self-contained with its own `main.tf`, `variable.tf`, and `outputs.tf`.

## Structure

```
modules/
├── networking/
│   ├── vpc/          # VPC, subnets (public/private/database), NAT gateway
│   ├── sg/           # Security groups for ALB, EC2 app, RDS, EFS
│   └── route53/      # Hosted zone + A alias records (apex and www → ALB)
├── compute/
│   ├── alb/          # Application Load Balancer, listeners, target groups
│   ├── asg/          # Launch template + Auto Scaling Group
│   └── ec2/          # Standalone EC2 instance (unused, kept for reference)
├── database/
│   ├── rds/          # PostgreSQL RDS instance
│   └── dynamodb/     # DynamoDB table (PAY_PER_REQUEST)
├── security/
│   ├── acm/          # ACM TLS certificate with Route53 DNS validation
│   ├── waf/          # WAFv2 Web ACL attached to ALB
│   ├── iam/          # EC2 IAM role and instance profile
│   ├── secretsmanager/ # RDS password secret
│   └── ssm/          # CloudWatch agent config parameter
├── storage/
│   ├── s3/           # ALB access logs and WAF logs buckets
│   └── efs/          # EFS filesystem with mount targets and access point
└── observability/
    ├── logs/         # CloudWatch log groups
    ├── alarms/       # CloudWatch metric alarms
    ├── notifications/ # SNS topic and email subscriptions
    └── dashboard/    # CloudWatch dashboard
```

## Conventions

- All modules accept a `tags` variable (`map(string)`) applied to every resource
- Outputs expose only what the consuming environment needs — no internal implementation details
- Modules do not hardcode region, account ID, or environment names

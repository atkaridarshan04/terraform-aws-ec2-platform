# compute/asg

Launch template and Auto Scaling Group for the EC2 application tier.

## Key Configuration

- **AMI:** Ubuntu (passed in via `ami_id`)
- **Instance type:** `t3.medium` (default in dev, configurable)
- **Capacity:** min 1, desired 2, max 4
- **Mixed instances policy:** 1 on-demand floor + spot (`t3.micro`, `t3a.micro`, `t3.small`) using `price-capacity-optimized`
- **Health check:** ELB (ALB health check gates ASG scaling decisions)
- **Scaling policy:** Target tracking at 60% average CPU
- **Instance refresh:** Rolling strategy (50% min healthy, checkpoints at 35/70/100%)
- **IMDSv2:** Enforced (`http_tokens = required`, hop limit = 1)
- **EBS:** 20 GB encrypted root volume (`gp2` dev / `gp3` prod)

## User Data

The ASG passes `user_data.tpl` (at the repo root) through `templatefile()` with these variables:

| Template variable    | Source                          |
|----------------------|---------------------------------|
| `db_host`            | RDS instance endpoint           |
| `db_secret_name`     | Secrets Manager secret name     |
| `aws_region`         | AWS region                      |
| `dynamodb_table_name`| DynamoDB table name             |
| `efs_id`             | EFS filesystem ID               |

## Inputs

| Variable                       | Description                              |
|--------------------------------|------------------------------------------|
| `ami_id`                       | EC2 AMI ID                               |
| `instance_type`                | Instance type (prod)                     |
| `private_subnets`              | Subnets for ASG instances                |
| `sg_id`                        | App security group ID                    |
| `alb_target_groups`            | Map of target group ARNs from ALB module |
| `db_host`                      | RDS endpoint                             |
| `db_secret_name`               | Secrets Manager secret name              |
| `aws_region`                   | AWS region                               |
| `dynamodb_table_name`          | DynamoDB table name                      |
| `efs_id`                       | EFS filesystem ID                        |
| `ec2_iam_role_name`            | IAM role name for the instance profile   |
| `ec2_iam_instance_profile_name`| IAM instance profile name                |
| `tags`                         | Tags for all resources                   |

## Outputs

`autoscaling_group_name`, `launch_template_id`, `launch_template_latest_version`

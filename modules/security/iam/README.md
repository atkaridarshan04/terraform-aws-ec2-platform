# security/iam

EC2 IAM role and instance profile used by all ASG instances.

## Attached Policies

| Policy | Type | Purpose |
|--------|------|---------|
| `AmazonSSMManagedInstanceCore` | AWS managed | SSM Session Manager (no SSH required) |
| `CloudWatchAgentServerPolicy` | AWS managed | CloudWatch agent metrics and log shipping |
| `read-db-secret` | Inline | `secretsmanager:GetSecretValue` scoped to the RDS secret ARN only |
| `dynamodb-health-check` | Inline | `dynamodb:PutItem`, `GetItem`, `Scan` scoped to the DynamoDB table ARN only |

## Inputs

| Variable             | Description                                    |
|----------------------|------------------------------------------------|
| `db_secret_arn`      | ARN of the Secrets Manager secret (scopes the inline policy) |
| `dynamodb_table_arn` | ARN of the DynamoDB table (scopes the inline policy) |
| `tags`               | Tags for all resources                         |

## Outputs

`ec2_iam_role_name`, `ec2_iam_instance_profile_name`, `ec2_iam_instance_profile_arn`, `ec2_iam_role_arn`

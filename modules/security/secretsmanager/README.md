# security/secretsmanager

Stores the RDS master password in AWS Secrets Manager.

## Secret naming

The secret is named `{tags.Project}/{tags.Environment}/db-password` (e.g. `high-availability-infra/dev/db-password`).

## Why

The password is never written into the launch template or `user_data`. At boot, each EC2 instance fetches it at runtime:

```bash
aws secretsmanager get-secret-value --secret-id <name> --query SecretString --output text
```

The EC2 IAM role (`security/iam`) is scoped to this specific secret ARN — no other secrets can be accessed.

## Inputs

| Variable      | Description           |
|---------------|-----------------------|
| `db_password` | RDS master password   |
| `tags`        | Tags for all resources|

## Outputs

`secret_arn`, `secret_name`

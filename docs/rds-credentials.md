# RDS Credentials & DB Host — How They Flow

## Overview

Two pieces of information are needed to connect to RDS from EC2: the **host endpoint** and the **password**. They are handled differently by design — the host is infrastructure state (safe to store in Terraform), the password is a secret (must never appear in state or source control).

## DB Host (`db_host`)

### Where it comes from

The RDS endpoint is an output of the `rds` module, which reads it from the deployed instance:

```
modules/database/rds/main.tf
  └── module "db" (terraform-aws-modules/rds)
        └── outputs: db_instance_endpoint  ("postgres-db.xxxx.ap-south-1.rds.amazonaws.com:5432")
```

### How it reaches EC2

Terraform injects it into the launch template at `apply` time via `templatefile()`:

```
environment/dev/main.tf
  └── module "asg"
        └── db_host = module.rds.db_instance_endpoint
              │
              ▼
        modules/compute/asg/main.tf
              └── templatefile("user_data.tpl", { db_host = var.db_host, ... })
                    │
                    ▼
              user_data.tpl
                    └── DB_HOST_RAW="${db_host}"   ← substituted at plan/apply
```

### Why this approach is fine

The endpoint is not sensitive — it's just a DNS name resolvable only inside the VPC (RDS is in database subnets, not publicly accessible). Storing it in Terraform state and the launch template is standard practice.

---

## DB Password

### Where it comes from

The password is provided by you at `terraform apply` time via `terraform.tfvars` (gitignored):

```
environment/dev/terraform.tfvars   ← gitignored by *.tfvars rule, never committed
  └── db_password = "..."
        │
        ▼
  var.db_password  (environment/dev/variables.tf, marked sensitive = true)
```

### How it's stored — Secrets Manager

Terraform creates a Secrets Manager secret from that value:

```
modules/security/secretsmanager/main.tf
  └── aws_secretsmanager_secret         → "{tags.Project}/{tags.Environment}/db-password"
  │                                        (e.g. "high-availability-infra/dev/db-password")
  └── aws_secretsmanager_secret_version → stores the plaintext value
```

The same value is also passed directly to RDS (`password_wo = var.db_password`) since RDS needs it at creation time. After that, the source of truth is Secrets Manager.

### How EC2 fetches it at boot

The password is **not** in the launch template. Instead, `user_data.tpl` fetches it at instance boot via the AWS CLI:

```bash
DB_PASS=$(aws secretsmanager get-secret-value \
  --secret-id "${db_secret_name}" \
  --region "${aws_region}" \
  --query SecretString \
  --output text)
```

`db_secret_name` and `aws_region` are injected by Terraform into `user_data` the same way `db_host` is — they're not sensitive, just configuration.

### Why EC2 is allowed to call Secrets Manager

The EC2 IAM role has a scoped inline policy added in `modules/security/iam/main.tf`:

```hcl
resource "aws_iam_role_policy" "read_db_secret" {
  policy = jsonencode({
    Statement = [{
      Effect   = "Allow"
      Action   = "secretsmanager:GetSecretValue"
      Resource = var.db_secret_arn   # scoped to this one secret only
    }]
  })
}
```

It can only read that one specific secret — not all secrets in the account.

---

## End-to-End Summary

```
terraform.tfvars (gitignored)
  │
  ├──▶ module.rds         → RDS created with this password
  └──▶ module.secrets     → password stored in Secrets Manager ("{project}/{env}/db-password")
                                │
                                └──▶ module.iam  → EC2 role gets GetSecretValue on that ARN
                                                        │
                                                        ▼
                                              EC2 boot (user_data.tpl)
                                                aws secretsmanager get-secret-value
                                                        │
                                                        ▼
                                              PGPASSWORD=$DB_PASS psql ...
```

## What Never Happens

| ❌ Bad practice | ✅ What this project does instead |
|---|---|
| Password hardcoded in `rds/main.tf` | Passed in via `var.db_password` |
| Password in `local.tf` or source control | Lives only in gitignored `terraform.tfvars` |
| Password in EC2 launch template | Fetched at boot from Secrets Manager |
| EC2 role allowed `secretsmanager:GetSecretValue` on `*` | Scoped to the single secret ARN |

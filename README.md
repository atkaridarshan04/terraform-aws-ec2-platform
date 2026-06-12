# HA RDS Deployment

A Terraform project that deploys a highly available web application stack on AWS with an Auto Scaling Group (ASG), Application Load Balancer (ALB), and a managed PostgreSQL RDS instance.

## Architecture

```
Internet
   │
   ▼
[ALB] (public subnets, multi-AZ)
   │
   ▼
[ASG – EC2 instances] (private subnets, nginx + psql client)
   │
   ▼
[RDS PostgreSQL] (database subnets, multi-AZ)
```

**Region:** `ap-south-1`

### Components

| Module | Description |
|--------|-------------|
| `vpc` | VPC with public, private, and database subnet tiers across multiple AZs |
| `sg` | Security groups for ALB, app instances, and RDS |
| `alb` | Application Load Balancer with target groups and health check (`/health`) |
| `asg` | Launch template + Auto Scaling Group; EC2 instances bootstrapped via `user_data.tpl` |
| `rds` | PostgreSQL RDS instance in database subnets |

## Project Structure

```
ha-rds-deployment/
├── bootstrap/          # One-time setup: creates S3 bucket for Terraform state
├── environment/
│   ├── dev/            # Dev environment root module
│   └── prod/           # Prod environment root module
├── modules/
│   ├── vpc/
│   ├── sg/
│   ├── alb/
│   ├── asg/
│   ├── rds/
│   └── ec2/            # Standalone EC2 module (currently unused)
├── assets/             # Screenshots
└── user_data.tpl       # EC2 bootstrap script (Terraform template)
```

## Bootstrap (First-Time Setup)

The `bootstrap/` directory creates the S3 bucket used for remote Terraform state. Run this once before deploying any environment.

```bash
cd bootstrap
terraform init
terraform apply
```

Note the output bucket name — add it to the environment's `backend.tf`.

## Deployment

```bash
cd environment/dev
terraform init
terraform plan
terraform apply
```

### Key Outputs

| Output | Description |
|--------|-------------|
| `alb_dns_name` | DNS name to reach the application |
| `db_instance_endpoint` | RDS connection endpoint passed to EC2 instances |
| `asg_name` | Auto Scaling Group name |
| `launch_template_id` | EC2 launch template ID |

## EC2 Bootstrap (`user_data.tpl`)

Each EC2 instance runs a bootstrap script on first launch that:

1. Installs `nginx` and `postgresql-client`
2. Waits up to 5 minutes for RDS to be reachable (retries every 15s)
3. Creates a `health_check` table and upserts the instance hostname
4. Serves an HTML status page at port 80 showing DB connection status, server hostname, private IP, and active server count

The `${db_host}` placeholder is injected by Terraform at deploy time.

## Screenshots

| Terraform Output | Web Page |
|-----------------|----------|
| ![tf_output](assets/tf_output.png) | ![web](assets/web.png) |

## Requirements

- Terraform >= 1.0
- AWS credentials configured (`~~ /.aws/credentials` or environment variables)
- S3 bucket for remote state (created by `bootstrap/`)

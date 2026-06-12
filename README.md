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
   │
   ▼
[CloudWatch] (metrics, logs, alarms, dashboard)
```

**Region:** `ap-south-1`

### Components

| Module | Description |
|--------|-------------|
| `networking/vpc` | VPC with public, private, and database subnet tiers across multiple AZs |
| `networking/sg` | Security groups for ALB, app instances, and RDS |
| `compute/alb` | Application Load Balancer with target groups and health check (`/health`) |
| `compute/asg` | Launch template + Auto Scaling Group; EC2 instances bootstrapped via `user_data.tpl` |
| `database/rds` | PostgreSQL RDS instance in database subnets |
| `observability` | CloudWatch agent config (SSM), log groups, alarms, and dashboard |

## Project Structure

```
ha-rds-deployment/
├── bootstrap/                  # One-time setup: creates S3 bucket for Terraform state
├── environment/
│   ├── dev/                    # Dev environment root module
│   └── prod/                   # Prod environment root module
├── modules/
│   ├── networking/
│   │   ├── vpc/
│   │   └── sg/
│   ├── compute/
│   │   ├── alb/
│   │   ├── asg/
│   │   └── ec2/                # Standalone EC2 module (currently unused)
│   ├── database/
│   │   └── rds/
│   └── observability/          # CloudWatch agent, log groups, alarms, dashboard
├── assets/                     # Screenshots
└── user_data.tpl               # EC2 bootstrap script (Terraform template)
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

1. Installs `nginx`, `postgresql-client`, and the CloudWatch agent
2. Fetches the CloudWatch agent config from SSM Parameter Store
3. Waits up to 5 minutes for RDS to be reachable (retries every 15s)
4. Creates a `health_check` table and upserts the instance hostname
5. Serves an HTML status page at port 80 showing DB connection status, server hostname, private IP, and active server count

The `${db_host}` placeholder is injected by Terraform at deploy time.

## Observability

The `observability` module sets up full CloudWatch monitoring for the stack:

| Resource | Description |
|----------|-------------|
| SSM Parameter | CloudWatch agent config (memory, disk, swap metrics) |
| Log Groups | `/aws/ec2/nginx/access`, `/aws/ec2/nginx/error`, `/aws/ec2/system` |
| Alarms | CPU, memory, disk, unhealthy host count, RDS connections |
| Dashboard | Single-pane view of ASG + RDS metrics |

EC2 instances push OS-level metrics (memory, disk) via the CloudWatch agent. Hypervisor-level metrics (CPU, network, disk I/O) flow automatically via `enable_monitoring = true` in the launch template.

## Screenshots

| Terraform Output | Web Page |
|-----------------|----------|
| ![tf_output](assets/tf_output.png) | ![web](assets/web.png) |

## Requirements

- Terraform >= 1.0
- AWS credentials configured (`~/.aws/credentials` or environment variables)
- S3 bucket for remote state (created by `bootstrap/`)

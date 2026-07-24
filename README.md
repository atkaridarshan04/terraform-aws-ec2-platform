# AWS EC2 Platform

A Terraform project that provisions a production-grade, highly available web stack on AWS —
multi-AZ Auto Scaling Group behind an ALB, PostgreSQL RDS, DynamoDB, EFS shared storage,
WAF, Route53 DNS, ACM TLS, and full CloudWatch observability.

---

## Requirements

| Tool | Version |
|------|---------|
| Terraform | >= 1.0 |
| AWS credentials | `~/.aws/credentials` or env vars |
| Remote state bucket | Created by `bootstrap/` (see [Quick Start](#quick-start)) |

> Commands in this README assume **region `ap-south-1`**. Change the `--region` flag if you deploy elsewhere.

---

## Architecture

```mermaid
flowchart TD
    Internet(["Internet"]) --> Route53["Route53<br/>DNS — apex + www A alias records → ALB"]
    Route53 --> ACM["ACM<br/>TLS certificate, DNS-validated via Route53"]
    ACM --> WAF["WAF<br/>Regional Web ACL — rate limiting, SQLi, common exploits"]
    WAF --> ALB["ALB<br/>Public subnets, multi-AZ, HTTP → HTTPS redirect, HTTPS:443"]
    ALB --> ASG["ASG / EC2<br/>Private subnets — nginx + psql client"]

    ASG --> RDS["RDS PostgreSQL<br/>Database subnets, multi-AZ"]
    ASG --> DDB["DynamoDB<br/>PAY_PER_REQUEST"]
    ASG --> EFS["EFS<br/>Shared filesystem, /mnt/efs"]

    ASG --> CW["CloudWatch<br/>Metrics, logs, alarms, dashboard"]
    CW --> SNS["SNS → Email<br/>Alerts on ALARM and OK transitions"]
```

---

## Project Structure

```
terraform-ha-web-stack/
├── bootstrap/              # One-time S3 bucket for Terraform remote state
├── environment/
│   ├── dev/                # Dev root module (local.tf, main.tf, variables.tf, outputs.tf)
│   └── prod/               # Prod root module
├── modules/
│   ├── networking/         # vpc, sg, route53
│   ├── compute/            # alb, asg
│   ├── database/           # rds, dynamodb
│   ├── security/           # acm, waf, iam, secretsmanager, ssm
│   ├── storage/            # s3, efs
│   └── observability/      # logs, alarms, notifications, dashboard
├── docs/                   # Deep-dive documentation per component
├── assets/                 # Screenshots
├── test.sh                 # Validation script — run on EC2 via SSM
└── user_data.tpl           # EC2 bootstrap script (Terraform templatefile)
```

---

## Modules

| Module | Description |
|--------|-------------|
| `networking/vpc` | VPC — public, private, and database subnet tiers across 2 AZs |
| `networking/sg` | Security groups for ALB, EC2, RDS, and EFS |
| `networking/route53` | Hosted zone + apex and www A alias records → ALB |
| `compute/alb` | ALB with HTTPS listener, HTTP → HTTPS redirect, health check |
| `compute/asg` | Launch template + ASG; bootstrapped via `user_data.tpl` |
| `database/rds` | PostgreSQL 17 — `db.t4g.micro` (dev) / `db.t4g.medium` (prod) |
| `database/dynamodb` | DynamoDB table `{project}-{env}-health-check`, PAY_PER_REQUEST |
| `security/acm` | ACM TLS certificate, DNS-validated; ARN passed to ALB |
| `security/waf` | WAFv2 Web ACL — rate limit, CommonRuleSet, KnownBadInputs, SQLi |
| `security/iam` | EC2 IAM role — SSM, CloudWatch agent, Secrets Manager, DynamoDB |
| `security/secretsmanager` | RDS password stored in Secrets Manager; fetched at boot, never in user_data |
| `security/ssm` | CloudWatch agent config stored in SSM Parameter Store |
| `storage/s3` | S3 buckets for ALB access logs and WAF logs |
| `storage/efs` | EFS filesystem — mount targets per AZ, `infra-demo` access point |
| `observability/logs` | CloudWatch log groups for nginx access/error and system logs |
| `observability/alarms` | 12 CloudWatch alarms across EC2, ALB, RDS, DynamoDB — wired to SNS |
| `observability/notifications` | SNS topic with CloudWatch publish policy + email subscriptions |
| `observability/dashboard` | CloudWatch dashboard — 14 widgets across EC2, ALB, RDS, DynamoDB |

---

## Quick Start

### 1. Bootstrap remote state (once)

```bash
cd bootstrap
terraform init && terraform apply
```

Note the output bucket name and set it in `environment/dev/backend.tf`.

### 2. Configure variables

```bash
cd environment/dev
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars — at minimum, set db_password
```

All other config (AMI, instance type, CIDR, ASG capacity, domain name, alert email addresses)
lives in `environment/dev/local.tf`.

### 3. Deploy

```bash
terraform init
terraform validate
terraform plan
terraform apply
```

### 4. Update nameservers at your registrar

After apply, Terraform outputs `name_servers` — four Route53 NS records.
Point your domain to these at your registrar (e.g. GoDaddy → **DNS → Nameservers → Enter my own**).

> DNS propagation is usually a few minutes, but can take up to 48 hours.

### 5. Verify DNS and TLS

```bash
dig NS <your-domain>

aws acm describe-certificate \
  --certificate-arn <acm_certificate_arn> \
  --region ap-south-1 \
  --query 'Certificate.Status'
# Expected output: "ISSUED"
```

Then visit `https://<your-domain>` — the status page shows live EFS, RDS, and DynamoDB connection results.

### 6. Confirm SNS subscriptions

Each address in `local.email_addresses` receives a confirmation email from AWS after `apply`.

> **Alarms will not deliver notifications until each subscription is confirmed.**

---

## Key Outputs

Run `terraform output` from `environment/dev/` after apply.

| Output | Description |
|--------|-------------|
| `name_servers` | Route53 NS records — point your registrar here |
| `alb_dns_name` | ALB DNS name |
| `acm_certificate_arn` | ACM certificate ARN |
| `acm_certificate_status` | Certificate status (should be `ISSUED`) |
| `db_instance_endpoint` | RDS connection endpoint |
| `asg_name` | Auto Scaling Group name |
| `waf_web_acl_arn` | WAF Web ACL ARN |
| `sns_critical_alerts_topic_arn` | SNS topic ARN for alarm notifications |
| `dashboard_name` | CloudWatch dashboard name |

---

## EC2 Bootstrap

Each instance runs `user_data.tpl` on first launch:

1. Installs nginx, postgresql-client, nfs-common, and AWS CLI v2
2. Adds `cwagent` to the `adm` group (required for nginx and syslog access)
3. Fetches CloudWatch agent config from SSM and starts the agent
4. Fetches IMDSv2 instance identity
5. Mounts EFS at `/mnt/efs` and writes a per-instance health file
6. Fetches the DB password from Secrets Manager (`{project}/{env}/db-password`)
7. Waits up to 5 minutes for RDS, creates the `health_check` table, upserts hostname
8. Writes a health-check item to DynamoDB (`hc-{hostname}`)
9. Serves an HTML status page on port 80 via nginx

---

## Security

| Control | Detail |
|---------|--------|
| WAF | Rate limiting (1000 req / 5 min), CommonRuleSet, KnownBadInputs, SQLiRuleSet, LinuxRuleSet, IPReputationList |
| WAF logs | All requests logged to S3; `authorization` and `cookie` headers redacted |
| Secrets | RDS password in Secrets Manager; IAM role scoped to that one secret ARN |
| IMDSv2 | Enforced — `http_tokens = required`, hop limit = 1 |
| Encryption | EBS encrypted, EFS encrypted at rest, WAF log bucket AES-256 |
| No SSH | Access via SSM Session Manager only (`AmazonSSMManagedInstanceCore`) |
| IAM | Least-privilege inline policies scoped to the specific secret, DynamoDB table, and EFS ARNs |

---

## Observability

| Resource | Detail |
|----------|--------|
| CloudWatch agent | Memory, disk, swap, CPU iowait, network, processes |
| Log groups | `/aws/ec2/nginx/access` (30d), `/aws/ec2/nginx/error` (90d), `/aws/ec2/system` (90d) |
| Alarms | 12 alarms — EC2 CPU/mem/disk, ALB unhealthy hosts/5xx, RDS CPU/connections/storage, DynamoDB throttles/errors |
| SNS | `{env}-critical-alerts` topic — notifies on both ALARM and OK transitions |
| Dashboard | `{project}-{environment}` — 14 widgets across EC2, ALB, RDS, DynamoDB |

See [`docs/`](docs/) for detailed per-component documentation.

---

## Validation & Troubleshooting

The status page at the ALB DNS (or your domain) is self-validating. For deeper diagnosis,
run `test.sh` directly on an instance via SSM:

```bash
# 1. Get an instance ID from the ASG
aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names <asg_name> \
  --region ap-south-1 \
  --query 'AutoScalingGroups[0].Instances[*].InstanceId' \
  --output table

# 2. Open a session and run the script
aws ssm start-session --target <instance-id> --region ap-south-1
sudo bash /home/ubuntu/test.sh
```

`test.sh` validates: AWS CLI, IMDSv2, Secrets Manager, EFS mount + read/write, RDS,
DynamoDB, nginx, CloudWatch agent, SSM agent, and log shipping.

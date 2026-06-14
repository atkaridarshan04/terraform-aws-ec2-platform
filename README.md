# terraform-aws-ha-web-stack

A Terraform project that provisions a production-grade, highly available web stack on AWS — multi-AZ ASG behind an ALB, PostgreSQL RDS, DynamoDB, EFS shared storage, WAF, Route53 DNS, ACM TLS, and full CloudWatch observability.

**Region:** `ap-south-1`

---

## Architecture

```
Internet
   │
   ▼
[Route53]   DNS — apex + www A alias records → ALB
   │
   ▼
[ACM]       TLS certificate, DNS-validated via Route53
   │
   ▼
[WAF]       Regional Web ACL — rate limiting, SQLi, common exploits
   │
   ▼
[ALB]       Public subnets, multi-AZ, HTTP→HTTPS redirect, HTTPS:443
   │
   ▼
[ASG / EC2] Private subnets — nginx + psql client
   ├──► [RDS PostgreSQL]  database subnets, multi-AZ
   ├──► [DynamoDB]        PAY_PER_REQUEST
   └──► [EFS]             shared filesystem, /mnt/efs
   │
   ▼
[CloudWatch]  metrics, logs, alarms, dashboard
   │
   ▼
[SNS → Email] alerts on ALARM + OK
```

---

## Modules

| Module | Description |
|--------|-------------|
| `networking/vpc` | VPC — public, private, and database subnet tiers across 2 AZs |
| `networking/sg` | Security groups for ALB, EC2, RDS, and EFS |
| `networking/route53` | Hosted zone + apex and www A alias records → ALB |
| `compute/alb` | ALB with HTTPS listener, HTTP→HTTPS redirect, health check |
| `compute/asg` | Launch template + ASG; bootstrapped via `user_data.tpl` |
| `database/rds` | PostgreSQL 17, `db.t4g.micro` dev / `db.t4g.medium` prod |
| `database/dynamodb` | DynamoDB table `{project}-{env}-health-check`, PAY_PER_REQUEST |
| `security/acm` | ACM TLS certificate, DNS-validated; ARN passed to ALB |
| `security/waf` | WAFv2 Web ACL — rate limit, CommonRuleSet, KnownBadInputs, SQLi |
| `security/iam` | EC2 IAM role — SSM, CloudWatch agent, Secrets Manager, DynamoDB |
| `security/secretsmanager` | RDS password in Secrets Manager; fetched at boot, never in user_data |
| `security/ssm` | CloudWatch agent config in SSM Parameter Store |
| `storage/s3` | S3 buckets for ALB access logs and WAF logs |
| `storage/efs` | EFS filesystem — mount targets per AZ, `infra-demo` access point |
| `observability/logs` | CloudWatch log groups for nginx access/error and system logs |
| `observability/alarms` | 12 CloudWatch alarms across EC2, ALB, RDS, DynamoDB — wired to SNS |
| `observability/notifications` | SNS topic with CloudWatch publish policy + email subscriptions |
| `observability/dashboard` | CloudWatch dashboard — 14 widgets across EC2, ALB, RDS, DynamoDB |

---

## Project Structure

```
terraform-aws-ha-web-stack/
├── bootstrap/              # One-time S3 bucket for Terraform remote state
├── environment/
│   ├── dev/                # Dev root module (local.tf, main.tf, variables.tf, output.tf)
│   └── prod/               # Prod root module (empty)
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
# edit terraform.tfvars — set db_password
```

All other config lives in `environment/dev/local.tf` — AMI, instance type, CIDR, ASG capacity, domain name, email addresses.

### 3. Deploy

```bash
terraform init
terraform validate
terraform plan
terraform apply
```

### 4. Update nameservers at your registrar

After apply, Terraform outputs `name_servers` — four Route53 NS records. Set these at your domain registrar (e.g. GoDaddy → **DNS → Nameservers → Enter my own**).

> Propagation is usually a few minutes, up to 48 hours.

### 5. Verify DNS and TLS

```bash
dig NS <your-domain>

aws acm describe-certificate \
  --certificate-arn <acm_certificate_arn> \
  --region ap-south-1 \
  --query 'Certificate.Status'
# Expected: "ISSUED"
```

Then visit `https://<your-domain>` — you should see the status page with EFS, RDS, and DynamoDB connection results.

### 6. Confirm SNS subscriptions

Each address in `local.email_addresses` receives a confirmation email from AWS after apply. **Alarms won't deliver until confirmed.**

---

## Key Outputs

| Output | Description |
|--------|-------------|
| `name_servers` | Route53 NS records — set at your registrar |
| `alb_dns_name` | ALB DNS name |
| `acm_certificate_arn` | ACM certificate ARN |
| `acm_certificate_status` | Certificate status (`ISSUED`) |
| `db_instance_endpoint` | RDS connection endpoint |
| `asg_name` | Auto Scaling Group name |
| `waf_web_acl_arn` | WAF Web ACL ARN |
| `sns_critical_alerts_topic_arn` | SNS topic ARN for alarm notifications |
| `dashboard_name` | CloudWatch dashboard name |

---

## EC2 Bootstrap (`user_data.tpl`)

Each instance runs on first launch:

1. Installs nginx, postgresql-client, nfs-common, AWS CLI v2
2. Adds `cwagent` to the `adm` group (required for nginx + syslog access)
3. Fetches CloudWatch agent config from SSM and starts the agent
4. Fetches IMDSv2 instance identity
5. Mounts EFS at `/mnt/efs`, writes a per-instance health file
6. Fetches the DB password from Secrets Manager (`{project}/{env}/db-password`)
7. Waits up to 5 min for RDS, creates `health_check` table, upserts hostname
8. Writes a health-check item to DynamoDB (`hc-{hostname}`)
9. Serves an HTML status page on port 80 via nginx

---

## Security

| Control | Detail |
|---------|--------|
| WAF | Rate limiting (1000 req/5 min), CommonRuleSet, KnownBadInputs, SQLiRuleSet, LinuxRuleSet, IPReputationList |
| WAF logs | All requests logged to S3; `authorization` and `cookie` headers redacted |
| Secrets | RDS password in Secrets Manager; IAM role scoped to that one secret ARN |
| IMDSv2 | Enforced — `http_tokens = required`, hop limit = 1 |
| Encryption | EBS encrypted, EFS encrypted at rest, WAF log bucket AES256 |
| No SSH | SSM Session Manager only — `AmazonSSMManagedInstanceCore` |
| IAM | Least-privilege inline policies scoped to specific secret, DynamoDB table, and EFS ARNs |

---

## Observability

| Resource | Detail |
|----------|--------|
| CloudWatch agent | Memory, disk, swap, CPU iowait, network, processes |
| Log groups | `/aws/ec2/nginx/access` (30d), `/aws/ec2/nginx/error` (90d), `/aws/ec2/system` (90d) |
| Alarms | 12 alarms — EC2 CPU/mem/disk, ALB unhealthy hosts/5xx, RDS CPU/connections/storage, DynamoDB throttles/errors |
| SNS | `{env}-critical-alerts` topic — notifies on ALARM and OK |
| Dashboard | `{project}-{environment}` — 14 widgets across EC2, ALB, RDS, DynamoDB |

See [`docs/`](docs/) for detailed documentation on each component.

---

## Instance Validation

The status page at the ALB DNS is self-validating. For deeper diagnosis, use `test.sh` via SSM:

```bash
# Get an instance ID
aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names <asg_name> \
  --region ap-south-1 \
  --query 'AutoScalingGroups[0].Instances[*].InstanceId' \
  --output table

# Connect and run
aws ssm start-session --target <instance-id> --region ap-south-1
sudo bash /home/ubuntu/test.sh
```

`test.sh` validates: AWS CLI, IMDSv2, Secrets Manager, EFS mount + read/write, RDS, DynamoDB, nginx, CloudWatch agent, SSM agent, and log shipping.

---

<!--## Screenshots

| Terraform Output | Status Page |
|-----------------|-------------|
| ![tf_output](assets/tf_output.png) | ![web](assets/web.png) |

----->

## Requirements

- Terraform >= 1.0
- AWS credentials configured (`~/.aws/credentials` or env vars)
- Remote state S3 bucket (created by `bootstrap/`)

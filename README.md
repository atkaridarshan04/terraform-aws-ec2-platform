# AWS High-Availability Web Stack with RDS, DynamoDB, EFS, WAF, Route53, ACM & Full Observability

A Terraform project that deploys a highly available web application stack on AWS with an Auto Scaling Group (ASG), Application Load Balancer (ALB), PostgreSQL RDS, DynamoDB, EFS shared storage, WAF, Route53 DNS, ACM TLS certificate, and full observability.

## Architecture

```
Internet
   │
   ▼
[Route53] (DNS — apex + www A alias records → ALB)
   │
   ▼
[ACM] (TLS certificate, DNS-validated via Route53)
   │
   ▼
[WAF] (Regional Web ACL — rate limiting, SQLi, common exploits)
   │
   ▼
[ALB] (public subnets, multi-AZ, HTTP→HTTPS redirect, HTTPS on port 443)
   │
   ▼
[ASG – EC2 instances] (private subnets, nginx + psql client)
   ├──► [RDS PostgreSQL]  (database subnets, multi-AZ)
   ├──► [DynamoDB]        (managed NoSQL, PAY_PER_REQUEST)
   └──► [EFS]             (shared filesystem, mounted at /mnt/efs, multi-AZ)
   │
   ▼
[CloudWatch] (metrics, logs, alarms, dashboard)
   │
   ▼
[SNS → Email] (critical alerts on ALARM + OK)
```

**Region:** `ap-south-1`

### Components

| Module | Description |
|--------|-------------|
| `networking/vpc` | VPC with public, private, and database subnet tiers across 2 AZs |
| `networking/sg` | Security groups for ALB, app instances, RDS, and EFS |
| `networking/route53` | Route53 hosted zone + A alias records (apex and www → ALB) |
| `compute/alb` | Application Load Balancer with target groups and health check (`/health`) |
| `compute/asg` | Launch template + Auto Scaling Group; EC2 instances bootstrapped via `user_data.tpl` |
| `database/rds` | PostgreSQL 17 RDS instance in database subnets |
| `database/dynamodb` | DynamoDB table (PAY_PER_REQUEST) with `user_id` hash key |
| `security/acm` | ACM TLS certificate (DNS-validated via Route53); ARN passed to ALB HTTPS listener |
| `security/waf` | WAFv2 Web ACL (rate limiting, CommonRuleSet, KnownBadInputs, SQLi) attached to ALB |
| `security/iam` | EC2 IAM role with SSM, CloudWatch agent, Secrets Manager, DynamoDB, and EFS permissions |
| `security/secretsmanager` | RDS password stored in Secrets Manager; fetched at boot, never in user_data |
| `security/ssm` | CloudWatch agent config stored in SSM Parameter Store |
| `storage/s3` | S3 buckets for ALB access logs and WAF logs |
| `storage/efs` | EFS filesystem with mount targets per AZ and `infra-demo` access point |
| `observability/logs` | CloudWatch log groups for nginx access, nginx error, and system logs |
| `observability/alarms` | CloudWatch alarms for EC2, ALB, RDS, and DynamoDB — all wired to SNS |
| `observability/notifications` | SNS topic with CloudWatch publish policy + email subscriptions |
| `observability/dashboard` | Single-pane CloudWatch dashboard (14 widgets across EC2, ALB, RDS, DynamoDB) |

## Project Structure

```
ha-rds-deployment/
├── bootstrap/                  # One-time setup: creates S3 bucket for Terraform state
├── environment/
│   ├── dev/                    # Dev environment root module
│   └── prod/                   # Prod environment root module (empty)
├── modules/
│   ├── networking/
│   │   ├── vpc/
│   │   ├── sg/
│   │   └── route53/            # Hosted zone + apex and www alias records
│   ├── compute/
│   │   ├── alb/
│   │   ├── asg/
│   │   └── ec2/                # Standalone EC2 module (currently unused)
│   ├── database/
│   │   ├── rds/
│   │   └── dynamodb/
│   ├── security/
│   │   ├── acm/                # TLS certificate with DNS validation via Route53
│   │   ├── waf/
│   │   ├── iam/
│   │   ├── secretsmanager/
│   │   └── ssm/
│   ├── storage/
│   │   ├── s3/
│   │   └── efs/
│   └── observability/
│       ├── logs/
│       ├── alarms/
│       ├── notifications/
│       └── dashboard/
├── docs/                       # Architecture and operational documentation
├── assets/                     # Screenshots
├── test.sh                     # Instance validation script (run on EC2 after deploy)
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

### 0. Create your tfvars file

`terraform.tfvars` is gitignored. Copy the example and fill in your value:

```bash
cd environment/dev
cp terraform.tfvars.example terraform.tfvars
# then edit terraform.tfvars and set db_password
```

### 1. Deploy with Terraform

```bash
cd environment/dev
terraform validate
terraform plan
terraform apply
```

After apply, Terraform prints `name_servers` — four NS records assigned by Route53 to your hosted zone.

### 2. Update Nameservers at Your Registrar (GoDaddy)

Route53 manages DNS for your domain, but your registrar must delegate to Route53's nameservers first.

- In the AWS Console, open Route53 → Hosted zones → your domain and copy the four NS records:
  ![Route53 NS Records](assets/route_53/route_53_mapping.png)

- In GoDaddy, go to **My Products → DNS → Nameservers → Change → Enter my own nameservers**, and paste all four:
  ![GoDaddy Nameserver Change](assets/route_53/godaddy_ns_change.png)

> Propagation typically takes a few minutes but can take up to 48 hours.

### 3. Verify Nameserver Propagation

```bash
dig NS <your-domain>
```

The `ANSWER SECTION` should list the four Route53 nameservers:

![NS Propagation Check](assets/route_53/check_ns_update.png)

### 4. Verify the ACM Certificate

Once nameservers propagate, ACM completes DNS validation automatically. Check the status:

```bash
aws acm describe-certificate \
  --certificate-arn <your-certificate-arn> \
  --region ap-south-1 \
  --query 'Certificate.Status'
```

Expected output: `"ISSUED"`

You can also visit `https://<your-domain>` in a browser to confirm the padlock and certificate:

![Valid SSL Certificate](assets/route_53/valid_ssl_cert.png)

After apply, confirm the SNS email subscriptions — both addresses in `local.email_addresses` will receive a confirmation email from AWS. Alarms will not deliver notifications until confirmed.

### Key Outputs

| Output | Description |
|--------|-------------|
| `name_servers` | Route53 NS records — update these at your registrar |
| `alb_dns_name` | DNS name to reach the application |
| `acm_certificate_arn` | ACM certificate ARN attached to the ALB HTTPS listener |
| `acm_certificate_status` | Certificate validation status (`ISSUED`) |
| `db_instance_endpoint` | RDS connection endpoint |
| `asg_name` | Auto Scaling Group name |
| `launch_template_id` | EC2 launch template ID |
| `waf_web_acl_arn` | WAF Web ACL ARN attached to the ALB |
| `sns_critical_alerts_topic_arn` | SNS topic ARN for alarm notifications |

## EC2 Bootstrap (`user_data.tpl`)

Each EC2 instance runs a bootstrap script on first launch that:

1. Installs `nginx`, `postgresql-client`, `nfs-common`, `curl`, `unzip`, and AWS CLI v2
2. Adds the `cwagent` user to the `adm` group (required to read nginx + syslog files)
3. Fetches the CloudWatch agent config from SSM and starts the agent
4. Fetches IMDSv2 instance identity (used by EFS, DynamoDB, and the status page)
5. Mounts EFS at `/mnt/efs` and writes a per-instance health file to `/mnt/efs/infra-demo/shared/`
6. Fetches the DB password from Secrets Manager at boot time (never stored in the launch template)
7. Waits up to 5 minutes for RDS to be reachable (retries every 15s); creates `health_check` table and upserts the instance hostname
8. Writes a health-check item to DynamoDB (`hc-{hostname}` key)
9. Serves an HTML status page at port 80 showing EFS, RDS, and DynamoDB connection status, hostname, private IP, and active server/item counts

## Security

| Control | Detail |
|---------|--------|
| WAF | Rate limiting (1000 req/5 min), CommonRuleSet, KnownBadInputsRuleSet, SQLiRuleSet |
| WAF logs | All requests logged to S3 (`aws-waf-logs-*`); `authorization` and `cookie` headers redacted |
| Secrets | RDS password in Secrets Manager; EC2 role scoped to that specific secret ARN only |
| IMDSv2 | Enforced on all instances (`http_tokens = required`, hop limit = 1) |
| Encryption | EBS volumes encrypted; EFS encrypted at rest; WAF log bucket encrypted (AES256) |
| SSM | No SSH required; Session Manager enabled via `AmazonSSMManagedInstanceCore` |
| IAM | Least-privilege inline policies: scoped to specific secret ARN, DynamoDB table ARN, and EFS ARN |

## Observability

| Resource | Detail |
|----------|--------|
| CloudWatch agent | Memory, disk (ext4), swap, CPU iowait, network, processes |
| Log groups | `/aws/ec2/nginx/access` (30d), `/aws/ec2/nginx/error` (90d), `/aws/ec2/system` (90d) |
| Alarms | 12 alarms across EC2/ASG, ALB, RDS, and DynamoDB — all send to SNS on ALARM and OK |
| SNS | `dev-critical-alerts` topic; email subscriptions require manual confirmation |
| Dashboard | `ha-rds-deployment` — 14 widgets: EC2 CPU/memory/disk, ALB requests/hosts/latency, RDS CPU/connections/storage, DynamoDB throttles/latency/errors |

See `docs/` for detailed documentation on each component.

## Instance Validation

The stack is self-validating — each instance runs the bootstrap script on launch and serves a status page at the ALB DNS showing DB connection status, hostname, and active server count. No external validation is required under normal conditions.

If something looks wrong (log streams missing, alarms in `INSUFFICIENT_DATA`, DB status failing on the web page), connect to an instance via SSM and run `test.sh` to diagnose.

**Connect to an instance:**

```bash
# Get an instance ID from the ASG
aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names <asg_name> \
  --region ap-south-1 \
  --query 'AutoScalingGroups[0].Instances[*].InstanceId' \
  --output table

# Start a session
aws ssm start-session --target <instance-id> --region ap-south-1
```

**Run the validation script:**

```bash
# Inside the SSM session
sudo bash /home/ubuntu/test.sh
```

Or upload and run in one step from your local machine:

```bash
aws ssm send-command \
  --instance-ids <instance-id> \
  --document-name "AWS-RunShellScript" \
  --parameters commands=["sudo bash /home/ubuntu/test.sh"] \
  --region ap-south-1 \
  --query 'Command.CommandId' \
  --output text

# Then check the output
aws ssm get-command-invocation \
  --command-id <command-id> \
  --instance-id <instance-id> \
  --region ap-south-1 \
  --query 'StandardOutputContent' \
  --output text
```

`test.sh` validates: AWS CLI, IMDSv2, Secrets Manager access, EFS mount + read/write, RDS connectivity, DynamoDB PutItem, nginx, CloudWatch agent, SSM agent, and log shipping.

## Screenshots
These are rough screenshots of the Terraform output and web page. Actual screenshots will vary.
| Terraform Output | Web Page |
|-----------------|----------|
| ![tf_output](assets/tf_output.png) | ![web](assets/web.png) |

## Requirements

- Terraform >= 1.0
- AWS credentials configured (`~/.aws/credentials` or environment variables)
- S3 bucket for remote state (created by `bootstrap/`)
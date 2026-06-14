# Module: compute/alb

Application Load Balancer in public subnets with HTTPS termination and HTTP→HTTPS redirect.

Uses the [`terraform-aws-modules/alb/aws`](https://registry.terraform.io/modules/terraform-aws-modules/alb/aws/latest) community module.

## Resources

| Resource | Description |
|----------|-------------|
| ALB | Public-facing, multi-AZ, in `public_subnets` |
| HTTP listener (port 80) | Permanent 301 redirect to HTTPS |
| HTTPS listener (port 443) | TLS termination via ACM certificate; forwards to `app` target group |
| Target group `app` | HTTP/80, instance type; health check on `/` |
| Security group | Ingress HTTP/80 + HTTPS/443 from `0.0.0.0/0`; egress to VPC CIDR only |
| Access logs | Shipped to the S3 bucket specified by `alb_log_bucket` |

## Health Check

| Setting | Value |
|---------|-------|
| Path | `/` |
| Protocol | HTTP |
| Interval | 30s |
| Timeout | 5s |
| Healthy threshold | 2 |
| Unhealthy threshold | 2 |

## Inputs

| Variable | Description |
|----------|-------------|
| `vpc_id` | VPC to place the ALB in |
| `public_subnets` | Public subnet IDs (one per AZ) |
| `acm_certificate_arn` | ACM certificate ARN for the HTTPS listener |
| `alb_log_bucket` | S3 bucket name for ALB access logs |
| `tags` | Tags applied to all resources |

## Outputs

| Output | Description |
|--------|-------------|
| `alb_arn` | ALB ARN |
| `alb_arn_suffix` | ARN suffix for CloudWatch metrics |
| `alb_dns_name` | DNS name — used as Route53 alias target |
| `alb_zone_id` | Hosted zone ID — used for Route53 alias records |
| `security_group_id` | ALB security group ID |
| `target_groups` | Map of target group attributes |

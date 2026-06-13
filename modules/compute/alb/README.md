# compute/alb

Application Load Balancer in public subnets, forwarding HTTP traffic to the ASG target group.

## Resources

- ALB (`terraform-aws-modules/alb/aws`)
- HTTP listener on port 80 → forwards to `app` target group
- Target group `app` (HTTP/80, instance type, health check on `/`)
- ALB-managed security group (HTTP/80 from `0.0.0.0/0`; egress to VPC CIDR only)
- ALB access logs → S3

## Health Check

| Setting              | Value |
|----------------------|-------|
| Path                 | `/`   |
| Interval             | 30s   |
| Healthy threshold    | 2     |
| Unhealthy threshold  | 2     |

## Inputs

| Variable        | Description                        |
|-----------------|------------------------------------|
| `vpc_id`        | VPC ID                             |
| `public_subnets`| Subnets to place the ALB in        |
| `alb_log_bucket`| S3 bucket name for access logs     |
| `tags`          | Tags for all resources             |

## Outputs

`alb_arn`, `alb_arn_suffix`, `alb_dns_name`, `security_group_id`, `target_groups`

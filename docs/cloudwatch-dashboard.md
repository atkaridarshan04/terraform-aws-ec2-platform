# CloudWatch Dashboard

## Overview

A single CloudWatch dashboard (`ha-rds-deployment`) provides a unified view of the entire stack. It is built with the native `aws_cloudwatch_dashboard` Terraform resource and renders 9 metric widgets across 3 rows in the CloudWatch console.

## Layout

The dashboard uses the CloudWatch 24-unit grid. Each widget is 8 units wide × 6 units tall.

```
┌────────────────────┬────────────────────┬────────────────────┐
│  EC2 CPU %         │  EC2 Memory %      │  EC2 Disk %        │  y=0  (ASG/EC2)
├────────────────────┼────────────────────┼────────────────────┤
│  ALB Request Count │  Healthy/Unhealthy │  Response Time p95 │  y=6  (ALB)
├────────────────────┼────────────────────┼────────────────────┤
│  RDS CPU %         │  RDS Connections   │  RDS Free Storage  │  y=12 (RDS)
└────────────────────┴────────────────────┴────────────────────┘
```

## Widget Reference

### Row 1 — EC2 / ASG

| Widget | Metric | Namespace | Stat | Notes |
|--------|--------|-----------|------|-------|
| EC2 CPU % | `CPUUtilization` | `AWS/EC2` | Average | Hypervisor metric; no agent needed |
| EC2 Memory % | `mem_used_percent` | `CWAgent` | Average | Requires CloudWatch agent |
| EC2 Disk % (/) | `disk_used_percent` | `CWAgent` | Average | Scoped to path `/`, fstype `ext4` |

### Row 2 — ALB

| Widget | Metric | Namespace | Stat | Notes |
|--------|--------|-----------|------|-------|
| ALB Request Count | `RequestCount` | `AWS/ApplicationELB` | Sum | Total requests per minute |
| Healthy / Unhealthy Hosts | `HealthyHostCount` + `UnHealthyHostCount` | `AWS/ApplicationELB` | Min / Max | Two series on one graph; unhealthy shown in red |
| Response Time p95 | `TargetResponseTime` | `AWS/ApplicationELB` | p95 | Backend latency at the 95th percentile |

### Row 3 — RDS

| Widget | Metric | Namespace | Stat | Notes |
|--------|--------|-----------|------|-------|
| RDS CPU % | `CPUUtilization` | `AWS/RDS` | Average | Scoped to `DBInstanceIdentifier` |
| RDS Connections | `DatabaseConnections` | `AWS/RDS` | Average | Watch against `max_connections` limit |
| RDS Free Storage | `FreeStorageSpace` | `AWS/RDS` | Minimum | Reported in bytes |

## Module Location

```
modules/observability/dashboard/
├── main.tf       # aws_cloudwatch_dashboard resource with jsonencode body
├── variable.tf   # asg_name, alb_arn_suffix, tg_arn_suffix, db_instance_identifier, aws_region
└── outputs.tf    # dashboard_name, dashboard_arn
```

## Viewing the Dashboard

After `terraform apply`, open:

```
https://{aws_region}.console.aws.amazon.com/cloudwatch/home#dashboards:name=ha-rds-deployment
```

Or from the Terraform output:

```bash
terraform output dashboard_name
```

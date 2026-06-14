# CloudWatch Dashboard

## Overview

A single CloudWatch dashboard (`{project}-{environment}`, e.g. `high-availability-infra-dev`) provides a unified view of the entire stack. It is built with the native `aws_cloudwatch_dashboard` Terraform resource and renders 14 metric widgets across 5 rows in the CloudWatch console.

## Layout

The dashboard uses the CloudWatch 24-unit grid. Each widget is 8 units wide × 6 units tall (12 units for the last DynamoDB row).

```
┌────────────────────┬────────────────────┬────────────────────┐
│  EC2 CPU %         │  EC2 Memory %      │  EC2 Disk %        │  y=0  (ASG/EC2)
├────────────────────┼────────────────────┼────────────────────┤
│  ALB Request Count │  Healthy/Unhealthy │  Response Time p95 │  y=6  (ALB)
├────────────────────┼────────────────────┼────────────────────┤
│  RDS CPU %         │  RDS Connections   │  RDS Free Storage  │  y=12 (RDS)
├────────────────────┼────────────────────┼────────────────────┤
│  DDB Read Throttle │  DDB Write Throttle│  DDB Latency       │  y=18 (DynamoDB)
├────────────────────────────┬─────────────────────────────────┤
│  DDB User Errors           │  DDB System Errors              │  y=24 (DynamoDB)
└────────────────────────────┴─────────────────────────────────┘
```

## Widget Reference

### Row 1 — EC2 / ASG

| Widget         | Metric              | Namespace | Stat    | Notes                              |
| -------------- | ------------------- | --------- | ------- | ---------------------------------- |
| EC2 CPU %      | `CPUUtilization`    | `AWS/EC2` | Average | Hypervisor metric; no agent needed |
| EC2 Memory %   | `mem_used_percent`  | `CWAgent` | Average | Requires CloudWatch agent          |
| EC2 Disk % (/) | `disk_used_percent` | `CWAgent` | Average | Scoped to path `/`, fstype `ext4`  |

### Row 2 — ALB

| Widget                    | Metric                                    | Namespace            | Stat      | Notes                                           |
| ------------------------- | ----------------------------------------- | -------------------- | --------- | ----------------------------------------------- |
| ALB Request Count         | `RequestCount`                            | `AWS/ApplicationELB` | Sum       | Total requests per minute                       |
| Healthy / Unhealthy Hosts | `HealthyHostCount` + `UnHealthyHostCount` | `AWS/ApplicationELB` | Min / Max | Two series on one graph; unhealthy shown in red |
| Response Time p95         | `TargetResponseTime`                      | `AWS/ApplicationELB` | p95       | Backend latency at the 95th percentile          |

### Row 3 — RDS

| Widget           | Metric                | Namespace | Stat    | Notes                                 |
| ---------------- | --------------------- | --------- | ------- | ------------------------------------- |
| RDS CPU %        | `CPUUtilization`      | `AWS/RDS` | Average | Scoped to `DBInstanceIdentifier`      |
| RDS Connections  | `DatabaseConnections` | `AWS/RDS` | Average | Watch against `max_connections` limit |
| RDS Free Storage | `FreeStorageSpace`    | `AWS/RDS` | Minimum | Reported in bytes                     |

### Row 4 — DynamoDB Throttles & Latency

| Widget               | Metric                      | Namespace      | Stat    | Notes                                                       |
| -------------------- | --------------------------- | -------------- | ------- | ----------------------------------------------------------- |
| DynamoDB Read Throttles  | `ReadThrottleEvents`    | `AWS/DynamoDB` | Sum     | Scoped to `TableName`; any throttle means capacity is exceeded |
| DynamoDB Write Throttles | `WriteThrottleEvents`   | `AWS/DynamoDB` | Sum     | Scoped to `TableName`                                       |
| DynamoDB Request Latency | `SuccessfulRequestLatency` | `AWS/DynamoDB` | Average | Three series: GetItem, PutItem, Query                      |

### Row 5 — DynamoDB Errors

| Widget               | Metric        | Namespace      | Stat | Notes                                                                 |
| -------------------- | ------------- | -------------- | ---- | --------------------------------------------------------------------- |
| DynamoDB User Errors   | `UserErrors`  | `AWS/DynamoDB` | Sum  | 4xx errors (bad requests, missing items, conditional check failures)  |
| DynamoDB System Errors | `SystemErrors`| `AWS/DynamoDB` | Sum  | 5xx errors (internal AWS errors); any non-zero value warrants investigation |

## Module Location

```
modules/observability/dashboard/
├── main.tf       # aws_cloudwatch_dashboard resource with jsonencode body
├── variable.tf   # asg_name, alb_arn_suffix, tg_arn_suffix, rds_instance_identifier, dynamodb_table_name, aws_region
└── outputs.tf    # dashboard_name, dashboard_arn
```

## Viewing the Dashboard

After `terraform apply`, open:

```
https://{aws_region}.console.aws.amazon.com/cloudwatch/home#dashboards:name=high-availability-infra-dev
```

Or from the Terraform output:

```bash
terraform output dashboard_name
```

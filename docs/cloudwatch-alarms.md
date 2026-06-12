# CloudWatch Alarms

## Overview

CloudWatch alarms monitor the three layers of the stack — EC2/ASG, ALB, and RDS — and transition to `ALARM` state when a metric breaches its threshold. No SNS topic is wired up by default; alarms are visible in the CloudWatch console and can be consumed by the dashboard or connected to SNS/Auto Scaling actions later.

## Alarm Inventory

### EC2 / ASG

| Alarm | Metric | Namespace | Threshold | Why |
|-------|--------|-----------|-----------|-----|
| `{asg}-cpu-high` | `CPUUtilization` | `AWS/EC2` | > 80% for 2 × 5 min | Sustained CPU pressure — scale out or investigate runaway process |
| `{asg}-mem-high` | `mem_used_percent` | `CWAgent` | > 80% for 2 × 5 min | Memory is invisible to the hypervisor; requires CloudWatch agent |
| `{asg}-disk-high` | `disk_used_percent` | `CWAgent` | > 85% for 2 × 5 min | Full disk on nginx host causes log write failures and 500s |

> `CWAgent` metrics only populate if the CloudWatch agent is running on the instances. See [cloudwatch-agent.md](./cloudwatch-agent.md).

### ALB

| Alarm | Metric | Namespace | Threshold | Why |
|-------|--------|-----------|-----------|-----|
| `{asg}-unhealthy-hosts` | `UnHealthyHostCount` | `AWS/ApplicationELB` | > 0 for 1 × 1 min | Any unhealthy target means traffic is being shed to fewer instances |
| `{asg}-alb-5xx` | `HTTPCode_ELB_5XX_Count` | `AWS/ApplicationELB` | > 10 for 2 × 5 min | Elevated 5xx from the ALB itself (not backend) — listener or routing issue |

### RDS

| Alarm | Metric | Namespace | Threshold | Why |
|-------|--------|-----------|-----------|-----|
| `postgres-db-connections-high` | `DatabaseConnections` | `AWS/RDS` | > 80 for 2 × 5 min | `db.t4g.micro` has a low `max_connections`; connection exhaustion causes app errors |
| `postgres-db-cpu-high` | `CPUUtilization` | `AWS/RDS` | > 80% for 2 × 5 min | Sustained RDS CPU — slow queries, missing indexes, or under-provisioned instance |
| `postgres-db-free-storage-low` | `FreeStorageSpace` | `AWS/RDS` | < 5 GB | RDS stops accepting writes when storage is full; early warning at 5 GB |

## Module Location

```
modules/observability/alarms/
├── main.tf       # All alarm resources (metric-alarm submodule)
├── variable.tf   # asg_name, alb_arn_suffix, tg_arn_suffix, db_instance_identifier, tags
└── outputs.tf    # ARN of each alarm
```

## Adding SNS Notifications

To get notified when an alarm fires, pass an SNS topic ARN via `alarm_actions` on each alarm:

```hcl
alarm_actions = [aws_sns_topic.alerts.arn]
ok_actions    = [aws_sns_topic.alerts.arn]
```

This is intentionally left out of the module to keep it environment-agnostic (dev vs prod may route to different topics).

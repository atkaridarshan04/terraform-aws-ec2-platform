# CloudWatch Alarms

## Overview

CloudWatch alarms monitor four layers of the stack — EC2/ASG, ALB, RDS, and DynamoDB — and notify via SNS on both `ALARM` (problem) and `OK` (recovery) state transitions. See [alerting.md](./alerting.md) for how the SNS wiring works end-to-end.

## Alarm Inventory

### EC2 / ASG

| Alarm             | Metric              | Namespace | Threshold           | Why                                                               |
| ----------------- | ------------------- | --------- | ------------------- | ----------------------------------------------------------------- |
| `{asg}-cpu-high`  | `CPUUtilization`    | `AWS/EC2` | > 80% for 2 × 5 min | Sustained CPU pressure — scale out or investigate runaway process |
| `{asg}-mem-high`  | `mem_used_percent`  | `CWAgent` | > 80% for 2 × 5 min | Memory is invisible to the hypervisor; requires CloudWatch agent  |
| `{asg}-disk-high` | `disk_used_percent` | `CWAgent` | > 85% for 2 × 5 min | Full disk on nginx host causes log write failures and 500s        |

> `CWAgent` metrics only populate if the CloudWatch agent is running on the instances. See [cloudwatch-agent.md](./cloudwatch-agent.md).

### ALB

| Alarm                   | Metric                   | Namespace            | Threshold          | Why                                                                        |
| ----------------------- | ------------------------ | -------------------- | ------------------ | -------------------------------------------------------------------------- |
| `{asg}-unhealthy-hosts` | `UnHealthyHostCount`     | `AWS/ApplicationELB` | > 0 for 1 × 1 min  | Any unhealthy target means traffic is being shed to fewer instances        |
| `{asg}-alb-5xx`         | `HTTPCode_ELB_5XX_Count` | `AWS/ApplicationELB` | > 10 for 2 × 5 min | Elevated 5xx from the ALB itself (not backend) — listener or routing issue |

### RDS

| Alarm                               | Metric                | Namespace | Threshold           | Why                                                                     |
| ----------------------------------- | --------------------- | --------- | ------------------- | ----------------------------------------------------------------------- |
| `{rds_identifier}-connections-high` | `DatabaseConnections` | `AWS/RDS` | > 80 for 2 × 5 min  | Low `max_connections` on small instance; exhaustion causes app errors   |
| `{rds_identifier}-cpu-high`         | `CPUUtilization`      | `AWS/RDS` | > 80% for 2 × 5 min | Sustained RDS CPU — slow queries, missing indexes, or under-provisioned |
| `{rds_identifier}-free-storage-low` | `FreeStorageSpace`    | `AWS/RDS` | < 5 GB              | RDS stops accepting writes when storage is full; early warning at 5 GB  |

### DynamoDB

| Alarm                          | Metric                | Namespace      | Threshold           | Why                                                                        |
| ------------------------------ | --------------------- | -------------- | ------------------- | -------------------------------------------------------------------------- |
| `{table}-read-throttles`       | `ReadThrottleEvents`  | `AWS/DynamoDB` | > 0 for 1 × 5 min   | Any read throttle means on-demand capacity is constrained; requests fail   |
| `{table}-write-throttles`      | `WriteThrottleEvents` | `AWS/DynamoDB` | > 0 for 1 × 5 min   | Any write throttle means on-demand capacity is constrained; writes fail    |
| `{table}-user-errors`          | `UserErrors`          | `AWS/DynamoDB` | > 10 for 2 × 5 min  | Elevated 4xx errors — bad requests or app-side logic bugs                  |
| `{table}-system-errors`        | `SystemErrors`        | `AWS/DynamoDB` | > 0 for 1 × 5 min   | Any DynamoDB internal (5xx) error warrants immediate investigation         |

## Module Location

```
modules/observability/alarms/
├── main.tf       # All alarm resources (metric-alarm submodule)
├── variable.tf   # asg_name, alb_arn_suffix, tg_arn_suffix, rds_instance_identifier, dynamodb_table_name, sns_topic_arn, tags
└── outputs.tf    # ARN of each alarm
```

## SNS Wiring

All 12 alarms send to the SNS topic on both state transitions:

```hcl
alarm_actions = [var.sns_topic_arn]   # fires when state → ALARM
ok_actions    = [var.sns_topic_arn]   # fires when state → OK (recovery)
```

`sns_topic_arn` is passed in from the environment:

```hcl
module "alarms" {
  sns_topic_arn = module.sns.critical_alerts_topic_arn
  ...
}
```

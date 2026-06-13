# observability/alarms

CloudWatch metric alarms for all four layers of the stack. All alarms notify the SNS topic on both `ALARM` and `OK` transitions.

See [`docs/cloudwatch-alarms.md`](../../../docs/cloudwatch-alarms.md) for the full alarm inventory and rationale.

## Alarms

### EC2 / ASG (3)
| Alarm | Threshold |
|-------|-----------|
| `{asg}-cpu-high` | CPU > 80% for 2 × 5 min |
| `{asg}-mem-high` | Memory > 80% for 2 × 5 min (CWAgent) |
| `{asg}-disk-high` | Disk `/` > 85% for 2 × 5 min (CWAgent) |

### ALB (2)
| Alarm | Threshold |
|-------|-----------|
| `{asg}-unhealthy-hosts` | UnhealthyHostCount > 0 for 1 × 1 min |
| `{asg}-alb-5xx` | 5xx count > 10 for 2 × 5 min |

### RDS (3)
| Alarm | Threshold |
|-------|-----------|
| `{rds}-connections-high` | Connections > 80 for 2 × 5 min |
| `{rds}-cpu-high` | CPU > 80% for 2 × 5 min |
| `{rds}-free-storage-low` | Free storage < 5 GB |

### DynamoDB (4)
| Alarm | Threshold |
|-------|-----------|
| `{table}-read-throttles` | ReadThrottleEvents > 0 for 1 × 5 min |
| `{table}-write-throttles` | WriteThrottleEvents > 0 for 1 × 5 min |
| `{table}-user-errors` | UserErrors > 10 for 2 × 5 min |
| `{table}-system-errors` | SystemErrors > 0 for 1 × 5 min |

## Inputs

| Variable                 | Description                          |
|--------------------------|--------------------------------------|
| `asg_name`               | Auto Scaling Group name              |
| `alb_arn_suffix`         | ALB ARN suffix for CW dimensions     |
| `tg_arn_suffix`          | Target group ARN suffix              |
| `rds_instance_identifier`| RDS instance identifier              |
| `dynamodb_table_name`    | DynamoDB table name                  |
| `sns_topic_arn`          | SNS topic ARN for alarm actions      |
| `tags`                   | Tags for all resources               |

## Outputs

ARN of each alarm (`alarm_cpu_high_arn`, `alarm_mem_high_arn`, etc.)

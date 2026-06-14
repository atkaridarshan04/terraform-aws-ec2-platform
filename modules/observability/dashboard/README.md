# observability/dashboard

Single CloudWatch dashboard covering all four layers of the stack. The dashboard name is derived from `tags.Project` and `tags.Environment` (e.g. `high-availability-infra-dev`).

See [`docs/cloudwatch-dashboard.md`](../../../docs/cloudwatch-dashboard.md) for the full layout, widget reference, and viewing instructions.

## Layout (14 widgets, 5 rows)

```
Row 1 (y=0)  │ EC2 CPU %     │ EC2 Memory %    │ EC2 Disk %         │
Row 2 (y=6)  │ ALB Requests  │ Healthy/Unhealt │ Response Time p95  │
Row 3 (y=12) │ RDS CPU %     │ RDS Connections │ RDS Free Storage   │
Row 4 (y=18) │ DDB Read Thro │ DDB Write Thro  │ DDB Latency        │
Row 5 (y=24) │ DDB User Errors (12u)           │ DDB System Errors  │
```

## Inputs

| Variable                 | Description                         |
|--------------------------|-------------------------------------|
| `asg_name`               | Auto Scaling Group name             |
| `alb_arn_suffix`         | ALB ARN suffix for CW metrics       |
| `tg_arn_suffix`          | Target group ARN suffix             |
| `rds_instance_identifier`| RDS instance identifier             |
| `dynamodb_table_name`    | DynamoDB table name                 |
| `aws_region`             | AWS region for dashboard URLs       |

## Outputs

`dashboard_name`, `dashboard_arn`

# networking/sg

Security groups for each layer of the stack.

## Security Groups

| Name        | Attached to       | Inbound                          | Outbound  |
|-------------|-------------------|----------------------------------|-----------|
| `app-sg`    | EC2 / ASG         | TCP 80 from `alb-sg`; all from self | All       |
| `postgres-sg` | RDS             | TCP 5432 from `app-sg` only      | All       |
| `efs-sg`    | EFS mount targets | TCP 2049 from `app-sg` only      | All       |

The `self-all` rule on `app-sg` allows all traffic between instances in the same ASG (e.g. inter-node communication).

ALB creates and manages its own security group via the ALB module — `alb_sg_id` is passed in as an input so `app-sg` can reference it.

See [security-groups.md](../../../docs/security-groups.md) for why the rules are chained via SG references instead of CIDRs, and what's deliberately left closed.

## Inputs

| Variable    | Description                    |
|-------------|--------------------------------|
| `vpc_id`    | VPC to create security groups in |
| `alb_sg_id` | ALB security group ID (for app-sg ingress rule) |
| `tags`      | Tags for all resources         |

## Outputs

`app_sg_id`, `db_sg_id`, `efs_sg_id`

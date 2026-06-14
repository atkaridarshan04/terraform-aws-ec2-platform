# database/rds

PostgreSQL 17 RDS instance in database subnets.

## Configuration

- Engine: PostgreSQL 17
- Instance class: `db.t4g.micro` (dev) / `db.t4g.medium` (prod)
- Storage: 20 GB gp2, auto-scales up to 100 GB
- Multi-AZ: disabled in dev, enabled in prod
- Publicly accessible: false
- Database name: `mydb`, username: `myuser`
- Password: passed in via `db_password` (stored in Secrets Manager, not here)
- Deletion protection: disabled in dev
- Performance Insights: enabled (7-day retention)
- Enhanced monitoring: enabled (60s interval)
- CloudWatch logs export: `postgresql` and `upgrade` logs

## Inputs

| Variable                 | Description                          |
|--------------------------|--------------------------------------|
| `rds_instance_identifier`| RDS instance identifier              |
| `db_sg_id`               | Security group for the RDS instance  |
| `database_subnet_group`  | Subnet group name for placement      |
| `db_password`            | Master password                      |
| `tags`                   | Tags for all resources               |

## Outputs

`db_instance_address`, `db_instance_endpoint`, `db_instance_arn`, `db_instance_engine`, `db_instance_engine_version_actual`, `db_instance_availability_zone`

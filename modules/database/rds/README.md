# database/rds

PostgreSQL 17 RDS instance in database subnets.

## Configuration

- Engine: PostgreSQL 17
- Instance class: `db.t3.micro` (dev)
- Storage: 20 GB gp2, encrypted
- Multi-AZ: disabled in dev, enable for prod
- Publicly accessible: false
- Database name: `mydb`, username: `myuser`
- Password: passed in via `db_password` (stored in Secrets Manager, not here)
- Deletion protection: disabled in dev

## Inputs

| Variable                 | Description                          |
|--------------------------|--------------------------------------|
| `db_sg_id`               | Security group for the RDS instance  |
| `database_subnet_group`  | Subnet group name for placement      |
| `db_password`            | Master password                      |
| `tags`                   | Tags for all resources               |

## Outputs

`db_instance_address`, `db_instance_endpoint`, `db_instance_arn`, `db_instance_engine`, `db_instance_engine_version_actual`, `db_instance_availability_zone`

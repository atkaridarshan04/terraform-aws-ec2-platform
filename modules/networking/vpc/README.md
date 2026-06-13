# networking/vpc

Creates the VPC with three subnet tiers across multiple AZs.

## Resources

- VPC (`terraform-aws-modules/vpc/aws`)
- Public subnets — ALB lives here; internet-facing
- Private subnets — EC2/ASG instances; outbound via NAT gateway
- Database subnets — RDS; no internet access
- Database subnet group
- NAT gateway (single in `dev`, one per AZ in prod)

## Subnet CIDR allocation (for a `10.0.0.0/16` VPC across 2 AZs)

| Tier     | AZ-a         | AZ-b         |
|----------|--------------|--------------|
| Public   | 10.0.0.0/24  | 10.0.1.0/24  |
| Database | 10.0.6.0/24  | 10.0.7.0/24  |
| Private  | 10.0.10.0/24 | 10.0.11.0/24 |

## Inputs

| Variable   | Description              |
|------------|--------------------------|
| `vpc_cidr` | CIDR block for the VPC   |
| `azs`      | List of AZs to deploy in |
| `tags`     | Tags for all resources   |

## Outputs

`vpc_id`, `public_subnets`, `private_subnets`, `database_subnet_group`, `azs`, `vpc_cidr_blocks`

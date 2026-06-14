# Module: networking/route53

Creates a Route53 hosted zone for the domain and adds `A` alias records (apex and `www`) pointing to the ALB.

Uses the [`terraform-aws-modules/route53/aws`](https://registry.terraform.io/modules/terraform-aws-modules/route53/aws/latest) community module (`~> 5.0`).

## Resources

| Resource | Description |
|----------|-------------|
| `module.zone` | Route53 hosted zone for `var.domain_name` |
| `module.records` | Apex (`@`) and `www` A alias records → ALB |

## Inputs

| Name | Type | Description |
|------|------|-------------|
| `domain_name` | `string` | Domain name for the hosted zone (e.g. `example.com`) |
| `alb_dns_name` | `string` | DNS name of the ALB (used as alias target) |
| `alb_zone_id` | `string` | Hosted zone ID of the ALB |
| `tags` | `map(string)` | Tags applied to all resources |

## Outputs

| Name | Description |
|------|-------------|
| `zone_id` | Route53 hosted zone ID |
| `name_servers` | List of NS records — update these at your registrar |

## Important

Destroying this module deletes the hosted zone and generates **new nameservers** on recreation. If that happens, you must update the nameservers at your registrar (e.g. GoDaddy) again.

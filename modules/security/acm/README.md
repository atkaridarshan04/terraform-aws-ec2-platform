# Module: security/acm

Provisions an ACM TLS certificate for the domain and `www` subdomain, validated automatically via DNS records created in Route53.

Uses the [`terraform-aws-modules/acm/aws`](https://registry.terraform.io/modules/terraform-aws-modules/acm/aws/latest) community module (`~> 5.0`).

## Resources

| Resource | Description |
|----------|-------------|
| `module.acm` | ACM certificate for `var.domain_name` + `www.*` SAN |
| DNS validation records | Written to the Route53 zone automatically by the module |

## Inputs

| Name | Type | Description |
|------|------|-------------|
| `domain_name` | `string` | Primary domain name for the certificate |
| `route53_zone_id` | `string` | Route53 zone ID used to create DNS validation records |
| `tags` | `map(string)` | Tags applied to the certificate |

## Outputs

| Name | Description |
|------|-------------|
| `certificate_arn` | ARN of the issued certificate — passed to the ALB HTTPS listener |
| `acm_certificate_status` | Current status (`ISSUED`, `PENDING_VALIDATION`, etc.) |
| `acm_validation_route53_record_fqdns` | FQDNs of the DNS validation records created in Route53 |

## Notes

- `wait_for_validation = true` — `terraform apply` blocks until the certificate status is `ISSUED`.
- The hosted zone must exist before this module runs. The `route53` module is instantiated first, and its `zone_id` output is passed here.
- The certificate ARN is passed to `modules/compute/alb` for the HTTPS listener.

# Route53 & ACM

This document covers DNS setup with Route53 and TLS certificate provisioning with ACM.

## Architecture

```
GoDaddy (registrar)
    │  nameservers updated to Route53 NS records
    ▼
Route53 Hosted Zone  (modules/networking/route53)
    ├── A  @    → ALB alias
    ├── A  www  → ALB alias
    └── CNAME   → ACM DNS validation record (auto-created by acm module)
                        │
                        ▼
                  ACM Certificate  (modules/security/acm)
                        │  certificate_arn
                        ▼
                  ALB HTTPS Listener (port 443)
```

## How It Works

### Route53 module

- Creates a public hosted zone for `domain_name`.
- Adds apex (`@`) and `www` **A alias** records pointing to the ALB.
- Outputs `name_servers` — these must be set at the domain registrar.

### ACM module

- Requests a certificate for `domain_name` and `www.<domain_name>`.
- Uses **DNS validation**: the module writes the required CNAME records into the Route53 zone automatically.
- `wait_for_validation = true` keeps `terraform apply` running until the certificate status reaches `ISSUED`.
- The resulting `certificate_arn` is passed to the ALB module for the HTTPS listener.

### ALB

- HTTP (port 80) → permanent redirect to HTTPS.
- HTTPS (port 443) → forwards to the `app` target group using the ACM certificate.

## Deployment

### 1. Deploy with Terraform

```bash
cd environment/dev
terraform validate
terraform plan
terraform apply
```

After apply, the `name_servers` output lists the four NS records for your hosted zone:

```
name_servers = tolist([
  "ns-xxx.awsdns-xx.com",
  "ns-xxx.awsdns-xx.net",
  "ns-xxx.awsdns-xx.org",
  "ns-xxx.awsdns-xx.co.uk",
])
```

### 2. Update Nameservers at Your Registrar (GoDaddy)

Route53 assigns authoritative nameservers when the hosted zone is created. You must point your domain at these before DNS validation can complete.

- In Route53, open the hosted zone and note the four NS records:
  ![Route53 NS Records](../assets/route_53/route_53_mapping.png)

- In GoDaddy, go to **My Products → DNS → Nameservers → Change → Enter my own nameservers**, and paste all four:
  ![GoDaddy Nameserver Change](../assets/route_53/godaddy_ns_change.png)

> Nameserver propagation typically takes a few minutes but can take up to 48 hours.

### 3. Verify Nameserver Propagation

```bash
dig NS <your-domain>
```

The `ANSWER SECTION` should show the four Route53 nameservers:

![NS Check](../assets/route_53/check_ns_update.png)

### 4. Verify the Certificate

Once nameservers propagate, ACM validates the certificate automatically. Check the status:

```bash
aws acm describe-certificate \
  --certificate-arn <certificate-arn> \
  --region ap-south-1 \
  --query 'Certificate.Status'
```

Expected output: `"ISSUED"`

You can also visit `https://<your-domain>` in a browser to confirm the padlock and certificate details:

![Valid SSL Certificate](../assets/route_53/valid_ssl_cert.png)

## Module Inputs / Outputs Reference

### `modules/networking/route53`

| Input | Description |
|-------|-------------|
| `domain_name` | Domain name for the hosted zone |
| `alb_dns_name` | ALB DNS name (alias target) |
| `alb_zone_id` | ALB hosted zone ID |
| `tags` | Resource tags |

| Output | Description |
|--------|-------------|
| `zone_id` | Route53 hosted zone ID |
| `name_servers` | NS records to set at the registrar |

### `modules/security/acm`

| Input | Description |
|-------|-------------|
| `domain_name` | Primary domain for the certificate |
| `route53_zone_id` | Zone ID for DNS validation records |
| `tags` | Resource tags |

| Output | Description |
|--------|-------------|
| `certificate_arn` | ARN passed to the ALB HTTPS listener |
| `acm_certificate_status` | Current certificate status |
| `acm_validation_route53_record_fqdns` | Validation record FQDNs |

## Important Notes

- **Destroying the route53 module** deletes the hosted zone. Recreation generates new nameservers — you must update GoDaddy again.
- The ACM certificate is regional (`ap-south-1`). For CloudFront you would need a separate `us-east-1` certificate.
- ACM certificates attached to ALB listeners are free.

# security/waf

WAFv2 Regional Web ACL attached to the ALB.

## Rules (in evaluation order)

| Priority | Rule | Action | Purpose |
|----------|------|--------|---------|
| 0 | Rate limit (1000 req / 5 min) | Block | Brute force and DDoS flood protection |
| 1 | `AWSManagedRulesCommonRuleSet` | Block | OWASP Top 10 — XSS, HTTP anomalies, scanner probes |
| 2 | `AWSManagedRulesKnownBadInputsRuleSet` | Block | Log4j, Spring4Shell, and other known exploit patterns |
| 3 | `AWSManagedRulesSQLiRuleSet` | Block | SQL injection patterns (critical — app uses PostgreSQL) |
| 4 | `AWSManagedRulesLinuxRuleSet` | Block | Linux-specific exploits and LFI path traversal attempts |
| 5 | `AWSManagedRulesAmazonIpReputationList` | Block | IPs on AWS threat intelligence lists (bots, scanners, TOR exits) |

## Logging

All requests (allow and block) are logged to the WAF S3 bucket (`aws-waf-logs-*`). The `authorization` and `cookie` headers are redacted from logs.

See [waf.md](../../../docs/waf.md) for why the rules are ordered this way and why those headers are redacted.

## Inputs

| Variable            | Description                        |
|---------------------|------------------------------------|
| `name`              | Name prefix for the Web ACL        |
| `alb_arn`           | ALB ARN to associate the ACL with  |
| `waf_log_bucket_arn`| S3 bucket ARN for WAF logs         |
| `tags`              | Tags for all resources             |

## Outputs

`web_acl_arn`

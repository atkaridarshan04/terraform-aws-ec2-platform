# security/waf

WAFv2 Regional Web ACL attached to the ALB.

## Rules (in evaluation order)

| Rule                   | Action | Purpose                                         |
|------------------------|--------|-------------------------------------------------|
| Rate limit (1000/5min) | Block  | Protects against brute force and DDoS           |
| `AWSManagedRulesCommonRuleSet` | Block | OWASP Top 10 common web exploits |
| `AWSManagedRulesKnownBadInputsRuleSet` | Block | Known malicious input patterns |
| `AWSManagedRulesSQLiRuleSet` | Block | SQL injection patterns |

## Logging

All requests (allow and block) are logged to the WAF S3 bucket (`aws-waf-logs-*`). The `authorization` and `cookie` headers are redacted from logs.

## Inputs

| Variable            | Description                        |
|---------------------|------------------------------------|
| `name`              | Name prefix for the Web ACL        |
| `alb_arn`           | ALB ARN to associate the ACL with  |
| `waf_log_bucket_arn`| S3 bucket ARN for WAF logs         |
| `tags`              | Tags for all resources             |

## Outputs

`web_acl_arn`

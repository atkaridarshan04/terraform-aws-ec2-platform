# WAF: Rule Chain & Logging

`modules/security/waf` attaches a regional WAFv2 Web ACL to the ALB. This document explains the reasoning behind the rule ordering and the logging setup — the "what" is already in the module's [README](../modules/security/waf/README.md).

## Why this priority order

```
priority 0  Rate limit (1000 req / 5 min)         ← cheapest check, runs first
priority 1  AWSManagedRulesCommonRuleSet
priority 2  AWSManagedRulesKnownBadInputsRuleSet
priority 3  AWSManagedRulesSQLiRuleSet             ← app talks to PostgreSQL
priority 4  AWSManagedRulesLinuxRuleSet
priority 5  AWSManagedRulesAmazonIpReputationList
```

WAF evaluates rules in priority order and stops at the first match. The rate limit is priority 0 deliberately: it's a simple counter check, far cheaper than running a request through five managed rule groups' pattern matching. A flood of junk traffic gets dropped at priority 0 before it ever reaches the more expensive managed rules — so the flood doesn't waste WAF evaluation capacity on requests that were going to be blocked anyway.

The managed rule groups are AWS-maintained pattern sets, chosen for what actually applies to this stack:

- **SQLi rule set is explicitly prioritized in the list because the app connects to PostgreSQL RDS** — this isn't a generic "include everything" choice, it's because SQL injection is a real path to the database this stack exposes.
- **Known Bad Inputs** covers exploit patterns like Log4j and Spring4Shell — relevant regardless of app language, since these tend to spray broadly.
- **Linux rule set** — LFI/path traversal patterns relevant to Linux-hosted EC2 instances.
- **IP reputation list** — blocks known bad actors (bots, scanners, TOR exit nodes) via AWS threat intel, independent of request content.

`override_action { none {} }` on the managed groups means each rule uses its own default action (mostly `Block`) rather than being downgraded to count-only.

## Logging & Redaction

```hcl
resource "aws_wafv2_web_acl_logging_configuration" "this" {
  log_destination_configs = [var.waf_log_bucket_arn]
  redacted_fields {
    single_header { name = "authorization" }
  }
  redacted_fields {
    single_header { name = "cookie" }
  }
}
```

All requests (allowed and blocked) are logged to S3 for later investigation. `authorization` and `cookie` headers are redacted before the log is written — without this, session tokens and API credentials sent by legitimate *and* malicious clients would land in plaintext in S3 logs, turning the log bucket itself into a credential leak surface.

The destination bucket name must start with `aws-waf-logs-` — this is an AWS-enforced naming requirement for WAF log delivery, not a project convention (see `modules/storage/s3/main.tf`).

## Reference

- `modules/security/waf/main.tf` — Web ACL, rules, logging config
- `modules/security/waf/README.md` — inputs/outputs and rule table

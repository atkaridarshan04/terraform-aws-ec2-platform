# storage/s3

S3 buckets for ALB access logs and WAF logs.

## Buckets

| Bucket | Purpose | Notes |
|--------|---------|-------|
| `alb_log_bucket` | ALB access logs | `attach_elb_log_delivery_policy = true` required for ALB to write |
| `waf_log_bucket` | WAF request logs | Must start with `aws-waf-logs-`; AES256 encrypted |

Both buckets have public access fully blocked and `force_destroy = true` (safe to destroy in dev).

## Inputs

| Variable        | Description           |
|-----------------|-----------------------|
| `alb_log_bucket`| Name of ALB log bucket|
| `waf_log_bucket`| Name of WAF log bucket|
| `tags`          | Tags for all resources|

## Outputs

`alb_log_bucket_name`, `waf_log_bucket_arn`

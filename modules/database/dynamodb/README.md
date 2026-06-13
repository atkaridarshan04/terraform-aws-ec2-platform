# database/dynamodb

DynamoDB table for application use and instance health-check tracking.

## Configuration

- Billing mode: `PAY_PER_REQUEST` (no capacity planning needed)
- Hash key: `user_id` (String)
- Encryption: AWS-managed (default)

## Usage in this stack

Each EC2 instance writes a health-check item at boot:

```json
{
  "user_id":     "hc-{hostname}",
  "instance_id": "i-xxxxxxxxxxxxxxxxx",
  "last_seen":   "2026-06-13T10:00:00Z"
}
```

This lets you see how many instances are active by scanning the table from the status page.

## Inputs

| Variable              | Description           |
|-----------------------|-----------------------|
| `dynamodb_table_name` | Name of the table     |
| `tags`                | Tags for all resources|

## Outputs

`dynamodb_table_arn`, `dynamodb_table_replica_stream_arns`

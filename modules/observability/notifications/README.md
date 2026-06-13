# observability/notifications

SNS topic for critical infrastructure alerts with email subscriptions.

## Resources

- SNS topic: `{env}-critical-alerts`
- Topic policy: allows `cloudwatch.amazonaws.com` to call `sns:Publish` (required — SNS is deny-by-default for service principals)
- Email subscriptions: one per address in `alert_email_addresses`

## Important: subscription confirmation

After `terraform apply`, each email address receives a **"Subscription Confirmation"** email from AWS. Alarms will not deliver notifications to that address until the link is clicked.

Check subscription status:
```bash
aws sns list-subscriptions-by-topic \
  --topic-arn <sns_critical_alerts_topic_arn> \
  --region ap-south-1 \
  --query 'Subscriptions[*].{Email:Endpoint,Status:SubscriptionArn}' \
  --output table
```

A confirmed subscription shows a full ARN. A pending one shows `PendingConfirmation`.

## Inputs

| Variable               | Description                        |
|------------------------|------------------------------------|
| `alert_email_addresses`| List of email addresses to subscribe|
| `tags`                 | Tags for all resources             |

## Outputs

`critical_alerts_topic_arn`, `critical_alerts_topic_name`

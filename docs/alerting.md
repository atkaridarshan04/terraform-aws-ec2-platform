# Alerting: How Alarms, SNS, and CloudWatch Policy Work Together

## Overview

```mermaid
flowchart TD
    A["CloudWatch Alarm (ALARM state)"] --> B["SNS Topic (critical-alerts)"]
    B --> C["Email Subscribers"]
```

---

## 1. Which Alarms Are Wired to SNS (and Why)

All 12 alarms notify SNS on both `ALARM` and `OK` transitions:

| Alarm | Reason |
|-------|--------|
| `*-unhealthy-hosts` | Directly means traffic is failing — needs immediate action |
| `*-alb-5xx` | Application is returning errors to users |
| `*-rds-connections-high` | Connection pool exhaustion leads to downtime |
| `*-rds-cpu-high` | RDS CPU saturation degrades the entire app |
| `*-rds-free-storage-low` | RDS running out of storage causes a hard crash |
| `*-cpu-high` | EC2 CPU saturation — ASG scaling may not have triggered |
| `*-mem-high` | Memory pressure not visible to the ASG scaler |
| `*-disk-high` | Disk full on an instance causes nginx/app failures |
| `*-read-throttles` | DynamoDB read requests being dropped — on-demand capacity constrained |
| `*-write-throttles` | DynamoDB write requests being dropped — on-demand capacity constrained |
| `*-user-errors` | Elevated DynamoDB 4xx errors indicate application-side logic bugs |
| `*-system-errors` | DynamoDB internal 5xx errors — any non-zero count warrants investigation |

In a larger production setup you would split into severity tiers (a `warning` topic for CPU/disk/throttles, a `critical` topic for unhealthy hosts/RDS down/DynamoDB system errors). For this stack, a single critical topic is appropriate.

### How It's Declared in Code

Each alarm in `modules/observability/alarms/main.tf` has:

```hcl
alarm_actions = [var.sns_topic_arn]   # fires when state → ALARM
ok_actions    = [var.sns_topic_arn]   # fires when state → OK (recovery)
```

`var.sns_topic_arn` is passed in from the environment's `main.tf`:

```hcl
module "alarms" {
  ...
  sns_topic_arn = module.sns.critical_alerts_topic_arn
}
```

Both `alarm_actions` and `ok_actions` are set so you get notified when a problem starts **and** when it resolves — otherwise you'd only know something broke, not that it recovered.

---

## 2. The SNS Topic and Its CloudWatch Publish Policy

The SNS topic is created in `modules/observability/notifications/main.tf`:

```hcl
topic_policy_statements = {
  cloudwatch_publish = {
    actions    = ["sns:Publish"]
    principals = [{
      type        = "Service"
      identifiers = ["cloudwatch.amazonaws.com"]
    }]
  }
}
```

### Why this policy is required

SNS topics are **deny-by-default**. By default, only the topic owner (your AWS account) can publish to it. CloudWatch is a separate AWS service — even though it's in your account, it authenticates as the `cloudwatch.amazonaws.com` service principal, not as your IAM user or role.

Without this policy, when an alarm transitions to ALARM state, CloudWatch attempts to call `sns:Publish` on the topic and gets an `AuthorizationError`. The alarm fires correctly in CloudWatch but no notification is ever sent — silently.

The policy grants `cloudwatch.amazonaws.com` the specific right to call `sns:Publish` on this topic, which is the minimum permission needed.

### What happens end-to-end when an alarm fires

1. A CloudWatch metric crosses its threshold (e.g. CPU > 80% for two 5-minute periods)
2. CloudWatch transitions the alarm state to `ALARM`
3. CloudWatch calls `sns:Publish` on the topic ARN listed in `alarm_actions`, authenticated as the `cloudwatch.amazonaws.com` service principal
4. SNS checks its resource policy — sees the `cloudwatch_publish` statement allows this — and accepts the message
5. SNS fans out to all subscriptions — in this case, email endpoints
6. Each subscriber receives an email with the alarm name, current metric value, threshold, and a link to the CloudWatch console

When the metric recovers below the threshold, the same flow runs for `ok_actions`, sending a recovery notification.

---

## 3. Email Subscription Confirmation

SNS email subscriptions require manual confirmation. After `terraform apply`, each address in `local.email_addresses` receives a "Subscription Confirmation" email from AWS.

**Until the link is clicked, that address will not receive any alarm emails** — the subscription stays in `PendingConfirmation` state and SNS silently drops messages to it.

Verify subscription status:
```bash
aws sns list-subscriptions-by-topic \
  --topic-arn <sns_critical_alerts_topic_arn> \
  --region ap-south-1 \
  --query 'Subscriptions[*].{Email:Endpoint,Status:SubscriptionArn}' \
  --output table
```

A confirmed subscription shows a full ARN. A pending one shows `PendingConfirmation`.

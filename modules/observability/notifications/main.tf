module "critical_alerts_topic" {
  source  = "terraform-aws-modules/sns/aws"
  version = "~> 6.0"

  name = "${var.tags.Environment}-critical-alerts"

  topic_policy_statements = {
    cloudwatch_publish = {
      actions = [
        "sns:Publish"
      ]

      principals = [{
        type        = "Service"
        identifiers = ["cloudwatch.amazonaws.com"]
      }]
    }
  }

  subscriptions = {
    for idx, email in var.alert_email_addresses :
    "email-${idx}" => {
      protocol = "email"
      endpoint = email
    }
  }

  tags = merge(
    var.tags,
    {
      Purpose = "Critical Infrastructure Alerts"
    }
  )
}
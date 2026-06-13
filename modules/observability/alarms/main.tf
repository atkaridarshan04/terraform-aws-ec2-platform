# ── EC2 / ASG ──────────────────────────────────────────────────────────────

module "alarm_cpu_high" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/metric-alarm"
  version = "~> 5.0"

  alarm_name          = "${var.asg_name}-cpu-high"
  alarm_description   = "EC2 CPU utilization > 80% for 2 consecutive 5-min periods"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  threshold           = 80

  namespace   = "AWS/EC2"
  metric_name = "CPUUtilization"
  period      = 300
  statistic   = "Average"

  dimensions = {
    AutoScalingGroupName = var.asg_name
  }

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]

  tags = var.tags
}

module "alarm_mem_high" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/metric-alarm"
  version = "~> 5.0"

  alarm_name          = "${var.asg_name}-mem-high"
  alarm_description   = "EC2 memory utilization > 80% (CloudWatch agent metric)"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  threshold           = 80

  namespace   = "CWAgent"
  metric_name = "mem_used_percent"
  period      = 300
  statistic   = "Average"

  dimensions = {
    AutoScalingGroupName = var.asg_name
  }

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]

  tags = var.tags
}

module "alarm_disk_high" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/metric-alarm"
  version = "~> 5.0"

  alarm_name          = "${var.asg_name}-disk-high"
  alarm_description   = "EC2 root disk usage > 85% (CloudWatch agent metric)"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  threshold           = 85

  namespace   = "CWAgent"
  metric_name = "disk_used_percent"
  period      = 300
  statistic   = "Average"

  dimensions = {
    AutoScalingGroupName = var.asg_name
    path                 = "/"
    fstype               = "ext4"
  }

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]

  tags = var.tags
}

# ── ALB ────────────────────────────────────────────────────────────────────

module "alarm_unhealthy_hosts" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/metric-alarm"
  version = "~> 5.0"

  alarm_name          = "${var.asg_name}-unhealthy-hosts"
  alarm_description   = "One or more ALB targets are unhealthy"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  threshold           = 0

  namespace   = "AWS/ApplicationELB"
  metric_name = "UnHealthyHostCount"
  period      = 60
  statistic   = "Maximum"

  dimensions = {
    LoadBalancer = var.alb_arn_suffix
    TargetGroup  = var.tg_arn_suffix
  }

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]

  tags = var.tags
}

module "alarm_alb_5xx" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/metric-alarm"
  version = "~> 5.0"

  alarm_name          = "${var.asg_name}-alb-5xx"
  alarm_description   = "ALB 5xx error rate elevated"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  threshold           = 10

  namespace   = "AWS/ApplicationELB"
  metric_name = "HTTPCode_ELB_5XX_Count"
  period      = 300
  statistic   = "Sum"

  dimensions = {
    LoadBalancer = var.alb_arn_suffix
  }

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]

  tags = var.tags
}

# ── RDS ────────────────────────────────────────────────────────────────────

module "alarm_rds_connections_high" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/metric-alarm"
  version = "~> 5.0"

  alarm_name          = "${var.rds_instance_identifier}-connections-high"
  alarm_description   = "RDS connection count > 80"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  threshold           = 80

  namespace   = "AWS/RDS"
  metric_name = "DatabaseConnections"
  period      = 300
  statistic   = "Average"

  dimensions = {
    DBInstanceIdentifier = var.rds_instance_identifier
  }

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]

  tags = var.tags
}

module "alarm_rds_cpu_high" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/metric-alarm"
  version = "~> 5.0"

  alarm_name          = "${var.rds_instance_identifier}-cpu-high"
  alarm_description   = "RDS CPU utilization > 80%"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  threshold           = 80

  namespace   = "AWS/RDS"
  metric_name = "CPUUtilization"
  period      = 300
  statistic   = "Average"

  dimensions = {
    DBInstanceIdentifier = var.rds_instance_identifier
  }

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]

  tags = var.tags
}

module "alarm_rds_free_storage_low" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/metric-alarm"
  version = "~> 5.0"

  alarm_name          = "${var.rds_instance_identifier}-free-storage-low"
  alarm_description   = "RDS free storage < 5 GB"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 1
  threshold           = 5368709120 # 5 GB in bytes

  namespace   = "AWS/RDS"
  metric_name = "FreeStorageSpace"
  period      = 300
  statistic   = "Minimum"

  dimensions = {
    DBInstanceIdentifier = var.rds_instance_identifier
  }

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]

  tags = var.tags
}


# ----- DynamoDB Alarms ----------
module "alarm_dynamodb_read_throttles" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/metric-alarm"
  version = "~> 5.0"

  alarm_name          = "${var.dynamodb_table_name}-read-throttles"
  alarm_description   = "DynamoDB read throttling detected"

  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  threshold           = 0

  namespace   = "AWS/DynamoDB"
  metric_name = "ReadThrottleEvents"
  statistic   = "Sum"
  period      = 300

  dimensions = {
    TableName = var.dynamodb_table_name
  }

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]

  tags = var.tags
}

module "alarm_dynamodb_write_throttles" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/metric-alarm"
  version = "~> 5.0"

  alarm_name          = "${var.dynamodb_table_name}-write-throttles"
  alarm_description   = "DynamoDB write throttling detected"

  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  threshold           = 0

  namespace   = "AWS/DynamoDB"
  metric_name = "WriteThrottleEvents"
  statistic   = "Sum"
  period      = 300

  dimensions = {
    TableName = var.dynamodb_table_name
  }

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]

  tags = var.tags
}

module "alarm_dynamodb_user_errors" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/metric-alarm"
  version = "~> 5.0"

  alarm_name        = "${var.dynamodb_table_name}-user-errors"
  alarm_description = "DynamoDB user errors detected"

  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  threshold           = 10

  namespace   = "AWS/DynamoDB"
  metric_name = "UserErrors"
  statistic   = "Sum"
  period      = 300

  dimensions = {
    TableName = var.dynamodb_table_name
  }

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]

  tags = var.tags
}

module "alarm_dynamodb_system_errors" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/metric-alarm"
  version = "~> 5.0"

  alarm_name        = "${var.dynamodb_table_name}-system-errors"
  alarm_description = "DynamoDB system errors detected"

  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  threshold           = 0

  namespace   = "AWS/DynamoDB"
  metric_name = "SystemErrors"
  statistic   = "Sum"
  period      = 300

  dimensions = {
    TableName = var.dynamodb_table_name
  }

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]

  tags = var.tags
}
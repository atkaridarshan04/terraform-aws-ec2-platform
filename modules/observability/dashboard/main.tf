resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.tags.Project}-${var.tags.Environment}"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 8
        height = 6
        properties = {
          title   = "EC2 CPU Utilization"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          metrics = [["AWS/EC2", "CPUUtilization", "AutoScalingGroupName", var.asg_name, { stat = "Average", period = 300 }]]
        }
      },
      {
        type   = "metric"
        x      = 8
        y      = 0
        width  = 8
        height = 6
        properties = {
          title   = "EC2 Memory Used %"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          metrics = [["CWAgent", "mem_used_percent", "AutoScalingGroupName", var.asg_name, { stat = "Average", period = 300 }]]
        }
      },
      {
        type   = "metric"
        x      = 16
        y      = 0
        width  = 8
        height = 6
        properties = {
          title   = "EC2 Disk Used % (/)"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          metrics = [["CWAgent", "disk_used_percent", "AutoScalingGroupName", var.asg_name, "path", "/", "fstype", "ext4", { stat = "Average", period = 300 }]]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 8
        height = 6
        properties = {
          title   = "ALB Request Count"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          metrics = [["AWS/ApplicationELB", "RequestCount", "LoadBalancer", var.alb_arn_suffix, { stat = "Sum", period = 60 }]]
        }
      },
      {
        type   = "metric"
        x      = 8
        y      = 6
        width  = 8
        height = 6
        properties = {
          title   = "ALB Healthy / Unhealthy Hosts"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          metrics = [
            ["AWS/ApplicationELB", "HealthyHostCount", "LoadBalancer", var.alb_arn_suffix, "TargetGroup", var.tg_arn_suffix, { stat = "Minimum", period = 60, label = "Healthy" }],
            ["AWS/ApplicationELB", "UnHealthyHostCount", "LoadBalancer", var.alb_arn_suffix, "TargetGroup", var.tg_arn_suffix, { stat = "Maximum", period = 60, label = "Unhealthy", color = "#d62728" }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 16
        y      = 6
        width  = 8
        height = 6
        properties = {
          title   = "ALB Target Response Time (p95)"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          metrics = [["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", var.alb_arn_suffix, { stat = "p95", period = 60 }]]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 12
        width  = 8
        height = 6
        properties = {
          title   = "RDS CPU Utilization"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          metrics = [["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", var.rds_instance_identifier, { stat = "Average", period = 300 }]]
        }
      },
      {
        type   = "metric"
        x      = 8
        y      = 12
        width  = 8
        height = 6
        properties = {
          title   = "RDS DB Connections"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          metrics = [["AWS/RDS", "DatabaseConnections", "DBInstanceIdentifier", var.rds_instance_identifier, { stat = "Average", period = 300 }]]
        }
      },
      {
        type   = "metric"
        x      = 16
        y      = 12
        width  = 8
        height = 6
        properties = {
          title   = "RDS Free Storage Space"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          metrics = [["AWS/RDS", "FreeStorageSpace", "DBInstanceIdentifier", var.rds_instance_identifier, { stat = "Minimum", period = 300 }]]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 18
        width  = 8
        height = 6
      
        properties = {
          title   = "DynamoDB Read Throttles"
          region  = var.aws_region
          view    = "timeSeries"
      
          metrics = [
            ["AWS/DynamoDB", "ReadThrottleEvents", "TableName", var.dynamodb_table_name, { stat = "Sum", period = 300 }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 8
        y      = 18
        width  = 8
        height = 6
      
        properties = {
          title   = "DynamoDB Write Throttles"
          region  = var.aws_region
          view    = "timeSeries"
      
          metrics = [
            ["AWS/DynamoDB", "WriteThrottleEvents", "TableName", var.dynamodb_table_name, { stat = "Sum", period = 300 }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 16
        y      = 18
        width  = 8
        height = 6
      
        properties = {
          title   = "DynamoDB Request Latency"
          region  = var.aws_region
          view    = "timeSeries"
      
          metrics = [
            ["AWS/DynamoDB", "SuccessfulRequestLatency", "TableName", var.dynamodb_table_name, "Operation", "GetItem", { stat = "Average", period = 300 }],
            ["...", "PutItem", { stat = "Average", period = 300 }],
            ["...", "Query", { stat = "Average", period = 300 }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 24
        width  = 12
        height = 6
      
        properties = {
          title   = "DynamoDB User Errors"
          region  = var.aws_region
          view    = "timeSeries"
      
          metrics = [
            ["AWS/DynamoDB", "UserErrors", "TableName", var.dynamodb_table_name, { stat = "Sum", period = 300 }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 24
        width  = 12
        height = 6
      
        properties = {
          title   = "DynamoDB System Errors"
          region  = var.aws_region
          view    = "timeSeries"
      
          metrics = [
            ["AWS/DynamoDB", "SystemErrors", "TableName", var.dynamodb_table_name, { stat = "Sum", period = 300 }]
          ]
        }
      }
    ]
  })
}

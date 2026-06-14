module "asg" {
  source = "terraform-aws-modules/autoscaling/aws"

  # Autoscaling group
  name = "${var.tags.Project}-${var.tags.Environment}-asg"

  min_size                  = var.asg_min_size
  max_size                  = var.asg_max_size
  desired_capacity          = var.asg_desired_capacity
  wait_for_capacity_timeout = "10m" # Wait for capacity to be available before scaling. In simple terms, the ASG will wait unitl timeout for the desired capacity to be available before scaling up.
  health_check_type         = "ELB" # Uses ELB health checks
  vpc_zone_identifier       = var.private_subnets

  # Attaches the ASG to the ALB target group for health checks.
  traffic_source_attachments = {
    app-alb = {
      traffic_source_identifier = var.alb_target_groups["app"].arn
      traffic_source_type       = "elbv2" # default
    }
  }

  # Lifecycle hook pauses an instance during `Launch` or `Termination` before continuing.
  initial_lifecycle_hooks = [
    {
      name                  = "ExampleStartupLifeCycleHook"        # Pauses the instance during `Launch` before continuing
      heartbeat_timeout     = 60                                   # Timeout for the heartbeat before continuing. Will wait up to this time for a notification before continuing.
      default_result        = "CONTINUE"                           # Default result to `continue` if no notification is received
      lifecycle_transition  = "autoscaling:EC2_INSTANCE_LAUNCHING" # Pauses the instance during `Launch` before continuing
      notification_metadata = jsonencode({ "hello" = "world" })    # Metadata to send with the notification
    },
    {
      name                  = "ExampleTerminationLifeCycleHook" # Pauses the instance during `Termination` before continuing
      default_result        = "CONTINUE"
      heartbeat_timeout     = 180
      lifecycle_transition  = "autoscaling:EC2_INSTANCE_TERMINATING" # Pauses the instance during `Termination` before continuing
      notification_metadata = jsonencode({ "goodbye" = "world" })
    }
  ]

  # Instance Refresh are Used for rolling updates.
  instance_refresh = {
    strategy = "Rolling" # Strategy for instance refresh, `Rolling` updates instances one at a time
    preferences = {
      checkpoint_delay       = 600           # Wait 10 minutes at each checkpoint.
      checkpoint_percentages = [35, 70, 100] # Percentages of instances to refresh at each checkpoint
      instance_warmup        = 300           # Wait 5 minutes after launch before considering healthy.
      min_healthy_percentage = 50            # Minimum percentage of healthy instances required during the refresh
      max_healthy_percentage = 100           # Maximum percentage of healthy instances allowed during the refresh
    }
    triggers = ["tag"] # Refresh starts if tags change.
  }

  # Launch template
  launch_template_name        = "${var.tags.Project}-${var.tags.Environment}-lt"
  launch_template_description = "Launch template for ${var.tags.Project} ${var.tags.Environment}"
  update_default_version      = true

  image_id      = var.ami_id
  instance_type = var.tags.Environment == "dev" ? "t3.micro" : var.instance_type
  user_data = base64encode(templatefile("${path.module}/../../../user_data.tpl", {
    db_host             = var.db_host
    db_secret_name      = var.db_secret_name
    aws_region          = var.aws_region
    dynamodb_table_name = var.dynamodb_table_name
    efs_id              = var.efs_id
  }))
  ebs_optimized     = true
  enable_monitoring = true

  # IAM role & instance profile
  create_iam_instance_profile = false # Will be created by the IAM module.
  iam_instance_profile_name   = var.ec2_iam_instance_profile_name
  iam_role_name               = var.ec2_iam_role_name
  iam_role_path               = "/ec2/"
  iam_role_description        = "IAM role for EC2 instances in the ${var.tags.Project}-${var.tags.Environment} ASG"
  iam_role_tags = {
    CustomIamRole = "Yes"
  }

  iam_role_policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore" # Allow SSM access for instance identity. No SSH required.
  }

  block_device_mappings = [
    {
      # Root volume
      device_name = "/dev/xvda" # Main OS disk
      no_device   = 0           # Means this device is attached by default.
      ebs = {
        delete_on_termination = true # Delete disk when EC2 is deleted.
        encrypted             = true # Encrypt disk.
        volume_size           = 20
        volume_type           = var.tags.Environment == "dev" ? "gp2" : "gp3"
      }
      }, {
      device_name = "/dev/sda1" # Data disk
      no_device   = 1           # Means this device is not attached by default.
      ebs = {
        delete_on_termination = true
        encrypted             = true
        volume_size           = 30
        volume_type           = "gp2"
      }
    }
  ]

  # Use any matching Capacity Reservation automatically. Used to optimize spot instance usage.
  capacity_reservation_specification = {
    capacity_reservation_preference = "open"
  }

  cpu_options = {
    core_count       = 1
    threads_per_core = var.tags.Environment == "dev" ? 1 : 2
  }

  credit_specification = {
    cpu_credits = var.tags.Environment == "dev" ? "standard" : "unlimited"
  }

  # Mixed Instance Policy lets ASG automatically fall back to on-demand if spot capacity is unavailable.
  # capacity_rebalance proactively replaces spot instances before AWS reclaims them (2-min notice).
  capacity_rebalance         = true
  use_mixed_instances_policy = true # required flag to activate mixed_instances_policy block
  mixed_instances_policy = {
    instances_distribution = {
      on_demand_base_capacity                  = 1                          # always keep 1 on-demand as a guaranteed floor
      on_demand_percentage_above_base_capacity = 0                          # everything above the floor = spot
      spot_allocation_strategy                 = "price-capacity-optimized" # balances interruption risk + price (recommended since 2023)
    }
    launch_template = { # override must be nested inside launch_template per the module docs
      override = [
        { instance_type = "t3.micro" },
        { instance_type = "t3a.micro" }, # AMD variant fallback pool — same perf, cheaper spot price
        { instance_type = "t3.small" },  # larger fallback if micro pools are exhausted
      ]
    }
  }

  # This will ensure imdsv2 is enabled, required, and a single hop which is aws security best practices
  # See https://docs.aws.amazon.com/securityhub/latest/userguide/autoscaling-controls.html#autoscaling-4
  metadata_options = {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # Forces IMDSv2 token usage.
    http_put_response_hop_limit = 1          # Single hop response limit. Prevents metadata access through containers/proxies.
  }

  network_interfaces = [
    {
      delete_on_termination = true
      description           = "eth0" # Primary network interface. Required.
      device_index          = 0
      security_groups       = [var.sg_id]
    },
    # {
    #   delete_on_termination = true
    #   description           = "eth1" # Secondary network interface. Optional.
    #   device_index          = 1
    #   security_groups       = ["sg-12345678"]
    # }
  ]

  tag_specifications = [
    {
      resource_type = "instance"
      tags          = { WhatAmI = "Instance" }
    },
    {
      resource_type = "volume"
      tags          = { WhatAmI = "Volume" }
    },
  ]

  # Target tracking — ASG automatically scales out/in to keep average CPU at 60%.
  # AWS creates and manages the underlying CloudWatch alarms internally.
  # Works alongside the alarm_cpu_high alarm: scaling policy acts, alarm notifies.
  scaling_policies = {
    cpu-target-tracking = {
      policy_type = "TargetTrackingScaling"
      target_tracking_configuration = {
        predefined_metric_specification = {
          predefined_metric_type = "ASGAverageCPUUtilization"
        }
        target_value     = 60.0
        disable_scale_in = false # allow scale-in when CPU drops
      }
    }
  }

  tags = var.tags
}

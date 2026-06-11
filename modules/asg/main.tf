module "asg" {
  source = "terraform-aws-modules/autoscaling/aws"

  # Autoscaling group
  name = "example-asg"

  min_size                  = 1
  max_size                  = 4
  desired_capacity          = 2
  wait_for_capacity_timeout = "10m" # Wait for capacity to be available before scaling. In simple terms, the ASG will wait unitl timeout for the desired capacity to be available before scaling up.
  health_check_type         = "EC2" # Uses EC2 status checks
  vpc_zone_identifier       = var.private_subnets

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
  launch_template_name        = "example-asg"
  launch_template_description = "Launch template example"
  update_default_version      = true

  image_id          = var.ami_id
  instance_type     = var.tags.Environment == "dev" ? "t3.micro" : var.instance_type
  ebs_optimized     = var.tags.Environment == "dev" ? false : true
  enable_monitoring = true

  # IAM role & instance profile
  create_iam_instance_profile = true # Used to attach the IAM role to an EC2 instance.
  iam_role_name               = "example-asg"
  iam_role_path               = "/ec2/"
  iam_role_description        = "EC2 IAM role example"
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

  instance_market_options = {
    market_type = "spot"
    spot_options = {
      block_duration_minutes = 60 # Request fixed duration spot.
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
    {
      resource_type = "spot-instances-request"
      tags          = { WhatAmI = "SpotInstanceRequest" }
    }
  ]

  tags = var.tags
}

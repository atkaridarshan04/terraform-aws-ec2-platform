# ASG Module

Wraps [terraform-aws-modules/autoscaling/aws](https://registry.terraform.io/modules/terraform-aws-modules/autoscaling/aws/latest) to provision an Auto Scaling Group with a Launch Template, IAM instance profile, lifecycle hooks, instance refresh, and ALB target group attachment.

---

## Usage

```hcl
module "asg" {
  source = "../../modules/asg"

  private_subnets   = module.vpc.private_subnets
  ami_id            = "ami-0abcdef1234567890"
  instance_type     = "t3.medium"
  sg_id             = module.sg.sg_id
  alb_target_groups = module.alb.target_groups
  tags              = local.tags
}
```

---

## ALB Attachment

The module attaches the ASG to an ALB target group via `traffic_source_attachments`.

`module.alb.target_groups` returns a **map of objects** (full `aws_lb_target_group` resource attributes).
The `traffic_source_identifier` field requires a **string ARN**, so you must extract `.arn`:

```hcl
# modules/asg/main.tf
traffic_source_attachments = {
  app-alb = {
    traffic_source_identifier = var.alb_target_groups["app"].arn  # .arn required — not the whole object
    traffic_source_type       = "elbv2"
  }
}
```

Passing `var.alb_target_groups["app"]` without `.arn` causes:

```
attribute "traffic_source_identifier": string required, but have object.
```

---

## Inputs

| Name                | Type           | Required | Description                                                                             |
| ------------------- | -------------- | -------- | --------------------------------------------------------------------------------------- |
| `tags`              | `map(string)`  | yes      | Tags applied to all resources. Also drives conditional logic for env-specific settings. |
| `private_subnets`   | `list(string)` | yes      | Private subnet IDs where EC2 instances are launched.                                    |
| `ami_id`            | `string`       | yes      | AMI ID for the launch template.                                                         |
| `instance_type`     | `string`       | yes      | EC2 instance type (used in production; dev always uses `t3.micro`).                     |
| `sg_id`             | `string`       | yes      | Security group ID attached to each instance's primary network interface.                |
| `alb_target_groups` | `any`          | yes      | The `target_groups` output from the ALB module. Key `"app"` must exist.                 |

---

## Outputs

| Name                             | Description                                  |
| -------------------------------- | -------------------------------------------- |
| `autoscaling_group_name`         | Name of the Auto Scaling Group               |
| `autoscaling_group_arn`          | ARN of the Auto Scaling Group                |
| `launch_template_id`             | ID of the Launch Template                    |
| `launch_template_arn`            | ARN of the Launch Template                   |
| `launch_template_latest_version` | Latest version number of the Launch Template |
| `iam_role_name`                  | Name of the IAM role attached to instances   |
| `iam_instance_profile_name`      | Name of the IAM instance profile             |

---

## Key Design Decisions

### Environment-based conditionals

Several settings branch on `var.tags.Environment == "dev"` to keep dev costs low:

| Setting              | dev                    | production                   |
| -------------------- | ---------------------- | ---------------------------- |
| `instance_type`      | `t3.micro` (hardcoded) | value of `var.instance_type` |
| `ebs_optimized`      | `false`                | `true`                       |
| `volume_type` (root) | `gp2`                  | `gp3`                        |
| `cpu_credits`        | `standard`             | `unlimited`                  |
| `threads_per_core`   | `1`                    | `2`                          |

### IMDSv2 (security)

```hcl
metadata_options = {
  http_endpoint               = "enabled"
  http_tokens                 = "required"   # blocks IMDSv1
  http_put_response_hop_limit = 1            # prevents container/proxy metadata access
}
```

Enforces IMDSv2 — required by AWS Security Hub control AutoScaling.4.

### Mixed Instances Policy (Spot + On-Demand)

This module uses `mixed_instances_policy` — the production-standard approach for balancing cost and reliability.

Pure options and why they fall short:

```
Pure Spot      → cheapest, but AWS can terminate with 2-min notice. One pool drying up kills capacity.
Pure On-Demand → fully reliable, but 3-4x more expensive. No reason to use exclusively for stateless workloads.
```

`mixed_instances_policy` solves both problems:

```hcl
capacity_rebalance         = true  # proactively replaces spot before AWS reclaims (before the 2-min notice)
use_mixed_instances_policy = true  # required flag — without this the block is completely ignored

mixed_instances_policy = {
  instances_distribution = {
    on_demand_base_capacity                  = 1    # guaranteed floor — always 1 on-demand, survives full spot outage
    on_demand_percentage_above_base_capacity = 0    # everything above the floor is spot
    spot_allocation_strategy                 = "price-capacity-optimized" # recommended since 2023 — balances price + interruption risk
  }
  launch_template = {
    override = [                      # ASG picks from these pools for spot capacity
      { instance_type = "t3.micro" },
      { instance_type = "t3a.micro" }, # AMD variant — same perf, cheaper spot price
      { instance_type = "t3.small" },  # larger fallback if micro pools are exhausted
    ]
  }
}
```

---

#### How the launch template and override work together

This is the most important thing to understand:

```
Launch Template (top-level settings in this module)
  └── image_id, user_data, security_groups, IAM role,
      block_device_mappings, metadata_options, etc.
              ↓  all inherited as-is
mixed_instances_policy.launch_template.override
  └── ONLY substitutes instance_type when AWS fills spot capacity
      Everything else comes from the base launch template
```

The `instance_type` at the top level is still required — it acts as the base/default for the launch template and covers the on-demand base capacity instances.
The `override` list is only evaluated when the ASG needs to fulfil spot capacity.

---

#### Spot allocation strategies compared

| Strategy                   | What it does                            | Use when                                        |
| -------------------------- | --------------------------------------- | ----------------------------------------------- |
| `lowest-price`             | Always picks cheapest pool              | Dev/test — interruptions acceptable             |
| `capacity-optimized`       | Picks pool with most available capacity | Minimise interruptions, don't care about price  |
| `price-capacity-optimized` | Balances both price and capacity depth  | **Production default** (recommended since 2023) |

---

#### `capacity_rebalance` explained

Without it:

```
AWS sends 2-min interruption notice
      ↓
Instance terminates
      ↓
ASG launches replacement
      ↓
Gap in capacity during replacement time
```

With `capacity_rebalance = true`:

```
AWS sends early rebalance recommendation signal (before the 2-min notice)
      ↓
ASG launches replacement instance first
      ↓
Old instance terminates only after replacement is healthy
      ↓
Zero capacity gap
```

---

#### Why 3+ instance types in override

If you only have one instance type and that spot pool is exhausted or interrupted:

```
ASG cannot launch new instances → capacity stuck at minimum
```

With 3 types across different pools:

```
t3.micro pool interrupted
      ↓
ASG tries t3a.micro pool → succeeds
      ↓
Capacity maintained automatically
```

AWS best practice is a minimum of 3 instance type families in the override list.

### Instance Refresh (rolling updates)

Changes to the launch template trigger a rolling refresh:

- Checkpoints at 35% → 70% → 100% of the fleet
- 10-minute pause at each checkpoint (`checkpoint_delay = 600`)
- 5-minute instance warmup before counting as healthy
- Minimum 50% healthy instances maintained throughout

### SSM Access (no SSH)

The IAM role includes `AmazonSSMManagedInstanceCore`, so instances are accessible via AWS Systems Manager Session Manager.
No key pair or open SSH port needed.

---

## Concepts

---

### 1. `no_device` in Block Device Mappings

Inside Launch Templates, AWS allows you to **override the block devices defined in the AMI**.

Suppose your AMI contains:

```
/dev/sda1  -> Root Volume
/dev/sdb   -> Data Volume
```

When an EC2 launches, both disks are attached automatically.

---

#### `no_device = 1`

```
Do NOT create this device
```

Example:

```hcl
{
  device_name = "/dev/sdb"
  no_device   = 1
}
```

AWS will suppress the `/dev/sdb` volume that exists in the AMI.

---

#### `no_device = 0`

```
No suppression — attach the device normally
```

In practice, `no_device = 0` is rarely seen.
Most people either set `no_device = 1` or omit it entirely.

---

#### Real-world usage

Imagine you have a custom AMI with:

```
20GB Root
500GB Data Disk
```

But for development you only want:

```
20GB Root
```

You can suppress the second disk:

```hcl
{
  device_name = "/dev/sdb"
  no_device   = 1
}
```

---

### 2. Capacity Reservation

Normally when you launch EC2:

```
AWS: "Let me find free capacity." → instance launches
```

Sometimes AWS may not have capacity available:

```
Huge Black Friday traffic
Region congestion
Large instance types
GPU instances
```

You may get:

```
InsufficientInstanceCapacity
```

---

#### What is Capacity Reservation?

AWS reserves hardware for you ahead of time.

Think of it like a hotel booking:

```
Without Reservation:  Arrive and hope a room exists
With Reservation:     Room already guaranteed
```

Example — reserve:

```
10 x m7i.large in us-east-1a
```

AWS guarantees those resources, even if everyone else is launching EC2s at the same time.

---

#### Your configuration

```hcl
capacity_reservation_specification = {
  capacity_reservation_preference = "open"
}
```

Means:

```
If a matching reservation exists in the account, use it automatically.
If no reservation exists, launch normally.
```

---

#### Other option

```hcl
capacity_reservation_preference = "none"
```

Means: ignore any existing reservations entirely.

---

#### Who uses this?

Mostly:

- Banks, Enterprises, Government
- SAP / Oracle workloads
- GPU workloads

For normal web applications — almost never used.

---

### 3. CPU Credits

Only applies to burstable instance families:

```
t2 / t3 / t3a / t4g
```

Examples: `t3.micro`, `t3.small`, `t3.medium`

---

#### Why credits exist

AWS gives cheap instances a small baseline CPU percentage, not a full CPU all the time.

Example:

```
Baseline = 10%
```

When the instance is idle:

```
CPU Usage = 2%  →  AWS accumulates credits
```

When the instance gets busy:

```
CPU Usage = 100%  →  Instance spends those credits
```

Real-world pattern:

```
Morning:   Idle    → earn credits
Afternoon: High load → spend credits
```

---

#### Standard Mode

```hcl
credit_specification = {
  cpu_credits = "standard"
}
```

When credits run out:

```
CPU gets throttled back to baseline

100% CPU
  ↓
  ↓
10% baseline CPU
```

Application slows down until credits recover.

---

#### Unlimited Mode

```hcl
cpu_credits = "unlimited"
```

AWS allows continued bursting even after credits are exhausted.
AWS bills extra for the overage.

---

#### Production recommendation

Use `"unlimited"` for T-series in production to prevent throttling under load.
Or simply use fixed-performance instance types like `m7i`, `c7i`, `r7i` where the credit system doesn't exist at all.

---

### 4. IMDS and IMDSv2

**IMDS** = Instance Metadata Service

A special endpoint inside every EC2 instance:

```bash
curl http://169.254.169.254/latest/meta-data/
```

It returns information the instance can use to discover itself:

```
Instance ID
AMI ID
Private IP
IAM Role Credentials
Availability Zone
Hostname
```

Example:

```bash
curl http://169.254.169.254/latest/meta-data/instance-id
# i-0123456789abcdef
```

Applications use this to discover who they are and what IAM role they have — without hardcoding anything.

---

#### Why IMDSv1 was a problem

Old version — any process on the server could call `169.254.169.254` and get metadata.

This created a well-known attack path:

```
Web App Vulnerability
      ↓
SSRF Attack
      ↓
Access Metadata Endpoint
      ↓
Steal IAM Credentials
```

---

#### What is SSRF?

Server-Side Request Forgery.

An attacker tricks your application into making HTTP requests on their behalf.
Instead of requesting `https://example.com`, the attacker makes it request `http://169.254.169.254`.

The application unknowingly fetches IAM credentials and may return them.

---

#### IMDSv2 fix

AWS introduced token-based access. You must first get a token, then use it:

```bash
# Step 1: Get token
TOKEN=$(curl -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")

# Step 2: Use token
curl -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/
```

Without a valid token → **Access Denied**.

This breaks SSRF attacks because the attacker's request cannot perform the PUT preflight to get a token.

---

#### Your configuration

```hcl
metadata_options = {
  http_endpoint               = "enabled"
  http_tokens                 = "required"   # IMDSv1 blocked, IMDSv2 enforced
  http_put_response_hop_limit = 1            # single hop only
}
```

---

#### What is `http_put_response_hop_limit = 1`?

Metadata token responses can only travel **1 network hop**.

Without this restriction:

```
EC2
 └─ Docker Container
      └─ Could reach metadata endpoint
```

With `hop_limit = 1`, AWS limits the TTL of the token response so it cannot be forwarded through containers or proxies — reducing the blast radius of a container escape or misconfigured proxy.

This is the standard secure configuration enforced by AWS Security Hub control **AutoScaling.4**.

# ASG Instance Hardening & Cost Strategy

This document covers `modules/compute/asg` settings that aren't self-explanatory from the resource block alone: IMDSv2, the mixed instances policy, instance refresh, and burstable CPU credits.

## IMDSv2 (`metadata_options`)

```hcl
metadata_options = {
  http_endpoint               = "enabled"
  http_tokens                 = "required"
  http_put_response_hop_limit = 1
}
```

### What problem this solves

EC2's instance metadata service (`169.254.169.254`) hands out IAM role credentials to anything that can reach it. IMDSv1 answers plain GET requests with no auth — so an SSRF bug in the app (e.g. a URL-fetching endpoint that doesn't validate its target) can be tricked into requesting that URL and leaking the instance's IAM credentials to an attacker.

### How the settings fix it

- `http_tokens = "required"` — IMDSv2. A caller must first `PUT` to fetch a session token, then send that token on the `GET`. A basic SSRF proxy that only forwards GETs can't complete the PUT step, so it can't get a token or read credentials.
- `http_put_response_hop_limit = 1` — caps the TTL on the token response by one network hop. Blocks metadata access relayed through a container or reverse proxy sitting in front of the instance.
- `http_endpoint = "enabled"` — metadata service is on at all (required, since SSM/CloudWatch agent and the user-data script rely on it).

### Verify

From inside an instance:

```bash
# IMDSv1-style call — should fail without a token
curl -s http://169.254.169.254/latest/meta-data/

# IMDSv2 — works
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/
```

Reference: [AWS Security Hub control autoscaling.4](https://docs.aws.amazon.com/securityhub/latest/userguide/autoscaling-controls.html#autoscaling-4).

## Mixed Instances Policy

```hcl
capacity_rebalance         = true
use_mixed_instances_policy = true
mixed_instances_policy = {
  instances_distribution = {
    on_demand_base_capacity                  = 1
    on_demand_percentage_above_base_capacity = 0
    spot_allocation_strategy                 = "price-capacity-optimized"
  }
  launch_template = {
    override = [
      { instance_type = "t3.micro" },
      { instance_type = "t3a.micro" },
      { instance_type = "t3.small" },
    ]
  }
}
```

### What problem this solves

Running the whole ASG on-demand is safe but expensive. Running it all on spot is cheap but every instance can be reclaimed by AWS with only a 2-minute warning — risky if it happens to all instances near-simultaneously (a capacity crunch on that instance type/AZ).

### How the settings balance it

- `on_demand_base_capacity = 1` — the first instance the ASG launches is always on-demand. Guarantees a floor that spot interruptions can't take away.
- `on_demand_percentage_above_base_capacity = 0` — everything above that floor is spot. Maximizes savings once the floor is covered.
- `override` pool (`t3.micro`, `t3a.micro`, `t3.small`) — spot capacity is requested across three instance types/pools instead of one. If AWS is out of `t3.micro` spot capacity, the ASG falls back to the other pools instead of failing to launch.
- `spot_allocation_strategy = "price-capacity-optimized"` — picks spot pools that are both cheap and have deep capacity (lower interruption odds), rather than pure lowest-price.
- `capacity_rebalance = true` — when AWS predicts a spot instance is about to be reclaimed, the ASG proactively launches a replacement *before* the 2-minute termination notice, instead of waiting for the instance to die first.

### Trade-off if you turn this off

Setting `use_mixed_instances_policy = false` gets you 100% on-demand — simpler, zero interruption risk, but no cost savings on the fleet above the base instance.

## Instance Refresh

```hcl
instance_refresh = {
  strategy = "Rolling"
  preferences = {
    checkpoint_delay       = 600
    checkpoint_percentages = [35, 70, 100]
    instance_warmup        = 300
    min_healthy_percentage = 50
    max_healthy_percentage = 100
  }
  triggers = ["tag"]
}
```

### What problem this solves

When the launch template changes (new AMI, new user data), the ASG needs to replace running instances without dropping below the capacity the ALB needs to keep serving traffic.

### How the settings work

- `triggers = ["tag"]` — a refresh only starts when tags change, not on every `apply`. Keeps unrelated config changes from silently cycling the fleet.
- `checkpoint_percentages = [35, 70, 100]` — refresh happens in three waves instead of all-at-once, so a bad AMI/user-data change only takes out ~35% of capacity before the rollout pauses.
- `checkpoint_delay = 600` — 10-minute pause at each checkpoint. Gives time to notice a bad rollout (via the alarms in `cloudwatch-alarms.md`) and cancel before the next wave.
- `min_healthy_percentage = 50` — the ASG can temporarily go below 100% capacity during the refresh rather than over-provisioning to replace instances 1-for-1.
- `instance_warmup = 300` — a newly launched instance isn't counted "healthy" until 5 minutes in, giving the app/user-data script time to finish bootstrapping before it's counted toward the checkpoint.

## Burstable CPU Credits (`credit_specification`, `cpu_options`)

```hcl
cpu_options = {
  core_count       = 1
  threads_per_core = var.tags.Environment == "dev" ? 1 : 2
}
credit_specification = {
  cpu_credits = var.tags.Environment == "dev" ? "standard" : "unlimited"
}
```

T-series instances (`t3.*`) earn CPU credits at idle and spend them under load; once credits run out, CPU is throttled to baseline.

- **dev** — `standard` credits + 1 thread/core. If dev traffic spikes and burns through credits, the instance throttles instead of costing extra — acceptable for a non-critical environment.
- **prod** — `unlimited` credits + 2 threads/core (hyperthreading on). Prod can burst past its credit balance under load (billed for the overage) instead of throttling and dropping requests.

## Lifecycle Hooks (placeholder)

```hcl
initial_lifecycle_hooks = [
  { name = "ExampleStartupLifeCycleHook", ... },
  { name = "ExampleTerminationLifeCycleHook", ... },
]
```

These are the module's **example hooks** — `notification_metadata` is literally `{"hello":"world"}` / `{"goodbye":"world"}`. They pause launch/termination and auto-`CONTINUE` after their timeout, so they currently have no real effect on behavior. Replace with real hook logic (e.g. draining connections, running a startup check) before relying on them for anything.

## Reference

- `modules/compute/asg/main.tf` — all blocks above, inline comments
- `modules/compute/asg/README.md` — "Key Configuration" summary table

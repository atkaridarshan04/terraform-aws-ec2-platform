# Security Groups: Trust Model

`modules/networking/sg` defines the network trust boundaries between every layer of the stack. This document explains *why* the rules are chained the way they are, not just what they allow.

## The Chain

```mermaid
flowchart TD
    Internet(["Internet<br/>0.0.0.0/0 : 80, 443"]) --> ALBSG["alb-sg<br/>(created by the ALB module)"]
    ALBSG -->|"TCP 80<br/>referenced_security_group_id (not a CIDR)"| APPSG["app-sg<br/>(EC2 / ASG)"]
    APPSG -->|"TCP 5432<br/>referenced_sg"| PGSG["postgres-sg<br/>(RDS)"]
    APPSG -->|"TCP 2049<br/>referenced_sg"| EFSSG["efs-sg<br/>(attached to each EFS mount target)"]
    APPSG -.->|"self-all: -1, all protocols<br/>(inter-node traffic between ASG members)"| APPSG
```

## Why `referenced_security_group_id`, not CIDR blocks

Every ingress rule in this module (except the ALB's own public 80/443) points at a **security group ID**, not an IP range:

- `app-sg` only accepts port 80 from whatever holds `alb-sg` — not "anything in the VPC."
- `postgres-sg` only accepts 5432 from `app-sg` — not "anything in the private subnets."
- `efs-sg` only accepts 2049 from `app-sg` — same pattern.

The difference matters: a CIDR-based rule (`10.0.0.0/16`) trusts *any* resource that happens to land in that subnet range. A SG-reference rule trusts only resources that are explicitly members of that SG. If someone later launches an unrelated EC2 instance into the private subnet, it still can't reach Postgres or EFS — it isn't in `app-sg`.

## Why `self-all` on `app-sg`

```hcl
self-all = {
  ip_protocol                  = "-1"
  referenced_security_group_id = "self"
}
```

Allows all instances that share `app-sg` (i.e. every ASG member) to talk to each other on any port. Needed for anything that assumes peer-to-peer reachability within the fleet — without it, ASG instances would be able to reach the ALB, RDS, and EFS, but not each other.

## What's deliberately *not* open

- **No SSH ingress** — the commented-out `ssh` block in `app-sg` is left as a reference, not enabled. Instance access goes through SSM Session Manager (see the IAM module's `AmazonSSMManagedInstanceCore` policy), which doesn't require an open port.
- **No direct internet ingress to `app-sg`** — only the ALB can reach it; instances aren't reachable except through the load balancer.

## Egress

All three SGs allow all outbound (`0.0.0.0/0`, all protocols). This stack doesn't restrict egress — instances need it for package installs, AWS API calls (SSM, CloudWatch, Secrets Manager, DynamoDB), and outbound app traffic. Locking down egress would need explicit VPC endpoint rules per AWS service used; not done here.

## Reference

- `modules/networking/sg/main.tf` — all three SG definitions
- `modules/networking/sg/README.md` — inputs/outputs and quick-reference table

# 1. What is `no_device`?

Inside Launch Templates, AWS allows you to **override the block devices defined in the AMI**.

Suppose your AMI contains:

```text
/dev/sda1  -> Root Volume
/dev/sdb   -> Data Volume
```

When an EC2 launches, both disks are attached automatically.

---

### `no_device = 1`

Means:

```text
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

### `no_device = 0`

Means:

```text
No suppression
```

In practice you rarely see:

```hcl
no_device = 0
```

Most people either:

```hcl
no_device = 1
```

or omit it entirely.

---

### Real-world usage

Imagine you have a custom AMI:

```text
20GB Root
500GB Data Disk
```

But for development you only want:

```text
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

# 2. What is Capacity Reservation?

Normally when you launch EC2:

```text
AWS:
"Let me find free capacity."
```

and the instance launches.

---

Sometimes AWS may not have capacity available.

Example:

```text
Huge Black Friday traffic
Region congestion
Large instance types
GPU instances
```

You may get:

```text
InsufficientInstanceCapacity
```

---

## Capacity Reservation

AWS reserves hardware for you ahead of time.

Think:

```text
Hotel Booking

Without Reservation:
Arrive and hope room exists

With Reservation:
Room already guaranteed
```

---

### Example

Reserve:

```text
10 x m7i.large
us-east-1a
```

AWS guarantees those resources.

Even if everyone else is launching EC2s.

---

### Your code

```hcl
capacity_reservation_specification = {
  capacity_reservation_preference = "open"
}
```

Means:

```text
If a matching reservation exists,
use it automatically.
```

---

### Other option

```hcl
capacity_reservation_preference = "none"
```

Means:

```text
Ignore reservations
```

---

### Who uses this?

Mostly:

* Banks
* Enterprises
* Government
* SAP workloads
* Oracle workloads
* GPU workloads

For normal web applications:

```text
Almost never used
```

---

# 3. What are CPU Credits?

Only applies to burstable instances:

```text
t2
t3
t3a
t4g
```

Examples:

```text
t3.micro
t3.small
t3.medium
```

---

## Why credits exist

AWS gives cheap instances.

A `t3.micro` doesn't get a full CPU all the time.

Instead:

```text
Small baseline CPU
+
Credit system
```

---

Imagine:

```text
Baseline = 10%
```

Instance idle:

```text
CPU Usage = 2%
```

AWS accumulates credits.

---

Later:

```text
CPU Usage = 100%
```

Instance spends those credits.

---

Example

```text
Morning:
Idle
Earn credits

Afternoon:
High load
Spend credits
```

---

## Standard Mode

```hcl
credit_specification = {
  cpu_credits = "standard"
}
```

When credits run out:

```text
CPU gets throttled
```

Example:

```text
100% CPU
↓
↓
↓
10% baseline CPU
```

Application becomes slow.

---

## Unlimited Mode

```hcl
cpu_credits = "unlimited"
```

AWS allows continued bursting.

Even after credits are exhausted.

AWS bills extra for the overage.

---

### Production recommendation

Usually:

```hcl
cpu_credits = "unlimited"
```

for T-series.

Or simply use:

```text
m7i
c7i
r7i
```

where credits don't exist.

---

# 4. What is IMDS?

IMDS =

```text
Instance Metadata Service
```

A special endpoint inside every EC2.

---

EC2 can call:

```bash
curl http://169.254.169.254/latest/meta-data/
```

and receive information about itself.

Examples:

```text
Instance ID
AMI ID
Private IP
IAM Role Credentials
AZ
Hostname
```

---

Example

```bash
curl http://169.254.169.254/latest/meta-data/instance-id
```

Output:

```text
i-0123456789abcdef
```

---

# Why is IMDS useful?

Applications can discover:

```text
Who am I?
Where am I running?
Which IAM role do I have?
```

without hardcoding anything.

---

# What is IMDSv1?

Old version.

Any process on the server could call:

```text
169.254.169.254
```

and obtain metadata.

---

This created security problems.

Example:

```text
Web App Vulnerability
      ↓
SSRF Attack
      ↓
Access Metadata Endpoint
      ↓
Steal IAM Credentials
```

This was one of the most common cloud attack paths.

---

# What is SSRF?

Server-Side Request Forgery.

Attacker tricks your application into making requests.

Instead of:

```text
https://example.com
```

the attacker makes it request:

```text
http://169.254.169.254
```

---

The application unknowingly fetches:

```text
IAM credentials
```

and returns them.

---

# IMDSv2 Fix

AWS introduced token-based access.

Before accessing metadata:

```text
Get Token
      ↓
Use Token
      ↓
Access Metadata
```

---

Flow:

```bash
TOKEN=$(curl -X PUT ...)
```

then

```bash
curl \
-H "X-aws-ec2-metadata-token:$TOKEN" \
http://169.254.169.254/latest/meta-data/
```

---

Without token:

```text
Access Denied
```

---

# Your configuration

```hcl
metadata_options = {
  http_endpoint = "enabled"
  http_tokens   = "required"
}
```

Meaning:

```text
Metadata service enabled
Only IMDSv2 allowed
IMDSv1 blocked
```

This is considered an AWS security best practice.

---

# What is `http_put_response_hop_limit = 1`?

This is another security control.

```hcl
http_put_response_hop_limit = 1
```

Means metadata responses can travel only:

```text
1 network hop
```

---

Why?

Suppose:

```text
EC2
 └─ Docker Container
```

Without restrictions:

```text
Container
   ↓
Metadata Endpoint
   ↓
IAM Credentials
```

could sometimes be reachable.

---

With:

```hcl
http_put_response_hop_limit = 1
```

AWS limits access and reduces the blast radius of container escape or proxy misconfigurations.

---

### What do most companies use in 2026?

For EC2 Launch Templates:

```hcl
metadata_options = {
  http_endpoint               = "enabled"
  http_tokens                 = "required"
  http_put_response_hop_limit = 1
}
```

This is the standard secure configuration and is often enforced by security teams, compliance checks, and tools like AWS Security Hub.

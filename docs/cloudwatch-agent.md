# CloudWatch Agent — How It Works

## Overview

EC2 instances in the ASG run the CloudWatch agent to push OS-level metrics and application logs to CloudWatch. These are metrics AWS cannot see from the hypervisor — memory, disk usage, swap, and process counts.

## End-to-End Flow

```mermaid
flowchart TD
    TF["Terraform"] --> IAM["modules/security/iam<br/>Creates EC2 IAM role"]
    IAM --> P1["AmazonSSMManagedInstanceCore<br/>(read SSM + use Session Manager)"]
    IAM --> P2["CloudWatchAgentServerPolicy<br/>(push metrics + logs to CloudWatch)"]

    TF --> SSM["modules/security/ssm<br/>Stores agent config in SSM Parameter Store"]
    SSM --> PARAM["/cloudwatch-agent/config<br/>(JSON, type: String)"]

    TF --> ASG["modules/compute/asg<br/>EC2 instances launched with that IAM role"]
    ASG --> UD["user_data.tpl runs on first boot"]
    UD --> S1["1. Install CloudWatch agent from AWS S3"]
    S1 --> S2["2. amazon-cloudwatch-agent-ctl:<br/>fetch config from SSM → apply → start (-s)"]
    S2 --> S3["3. Registers as systemd service<br/>(survives reboots)"]
    S3 --> S4["4. Pushes metrics + logs to CloudWatch"]
```

## Why SSM Parameter Store for the Config

The agent config is stored in SSM rather than hardcoded in `user_data` because:

- **No instance replacement needed to update config** — update the SSM parameter, re-run `fetch-config` on the instance (or via SSM Run Command across the fleet), done.
- **Separation of concerns** — Terraform manages infrastructure; the config file (`cw_agent_config.json`) is independently readable and editable.
- If the config were in `user_data`, any change would trigger a new launch template version and a full instance refresh across the ASG.

## IAM Role — Why Two Policies

| Policy | Why needed |
|--------|-----------|
| `AmazonSSMManagedInstanceCore` | Allows `amazon-cloudwatch-agent-ctl` to call `ssm:GetParameter` to fetch the config. Also enables Session Manager (no SSH needed). |
| `CloudWatchAgentServerPolicy` | Allows the agent to call `cloudwatch:PutMetricData` and `logs:PutLogEvents` to push metrics and logs. Without this, the agent starts but all pushes fail silently with permission denied. |

## What the Agent Collects

Defined in `modules/security/ssm/cw_agent_config.json`:

| Metric group | Key measurements |
|---|---|
| `mem` | `mem_used_percent`, `mem_available_percent` |
| `disk` | `used_percent`, `inodes_free` on `/` |
| `diskio` | `reads`, `writes`, `io_time` |
| `swap` | `swap_used_percent` |
| `cpu` | `cpu_usage_iowait`, `cpu_usage_steal` (gaps not covered by EC2 detailed monitoring) |
| `net` | bytes sent/recv, dropped packets on `eth0` |
| `netstat` | TCP established + TIME_WAIT |
| `processes` | running, sleeping, dead counts |

All metrics are tagged with `AutoScalingGroupName`, `InstanceId`, and `InstanceType` via `append_dimensions`, so you can filter per-instance or aggregate per-ASG in CloudWatch.

## What EC2 Detailed Monitoring Already Covers

`enable_monitoring = true` in the launch template activates EC2 detailed monitoring — these metrics come from the AWS hypervisor at 1-minute resolution and do **not** require the agent:

- CPUUtilization
- NetworkIn / NetworkOut
- DiskReadOps / DiskWriteOps
- StatusCheckFailed

The agent fills in the gaps that the hypervisor cannot see (anything inside the OS).

## Log Groups

| Log group | Source file |
|---|---|
| `/aws/ec2/nginx/access` | `/var/log/nginx/access.log` |
| `/aws/ec2/nginx/error` | `/var/log/nginx/error.log` |
| `/aws/ec2/system` | `/var/log/syslog` |

> The `cwagent` user is added to the `adm` group in `user_data.tpl` so it can read nginx and syslog files (owned `root:adm 640` on Ubuntu). Without this, the agent starts successfully but no log streams appear in CloudWatch.

Each log stream is named `{instance_id}` so logs from each instance are separated automatically.

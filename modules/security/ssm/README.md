# security/ssm

Stores the CloudWatch agent configuration in SSM Parameter Store.

## Why

The CloudWatch agent on each EC2 instance fetches its config from SSM at boot:

```bash
amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 -s -c ssm:/cloudwatch-agent/config
```

Storing config in SSM means you can update the agent configuration without rebuilding AMIs or redeploying instances — just update the parameter and restart the agent.

## What the config covers

- CPU, memory, disk (`/`), swap, network, process metrics
- nginx access log → `/aws/ec2/nginx/access`
- nginx error log → `/aws/ec2/nginx/error`
- syslog → `/aws/ec2/system`

## Inputs

| Variable | Description            |
|----------|------------------------|
| `tags`   | Tags for all resources |

## Outputs

`ssm_parameter_name`

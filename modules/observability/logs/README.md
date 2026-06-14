# observability/logs

CloudWatch log groups for nginx and system logs shipped by the CloudWatch agent on each EC2 instance.

## Log Groups

| Log Group                 | Retention | Source                          |
|---------------------------|-----------|---------------------------------|
| `/aws/ec2/nginx/access`   | 30 days   | `/var/log/nginx/access.log`     |
| `/aws/ec2/nginx/error`    | 90 days   | `/var/log/nginx/error.log`      |
| `/aws/ec2/system`         | 90 days   | `/var/log/syslog`               |

Nginx access logs have shorter retention — high volume, less useful after 30 days. Error and system logs are kept longer for incident post-mortems.

The CloudWatch agent config (stored in SSM) references these exact group names. The agent must be running on each instance and `cwagent` must be in the `adm` group to read nginx and syslog files (both are `root:adm 640`).

## Inputs

| Variable | Description |
|----------|-------------|
| `tags`   | Tags for all resources |
| `nginx_access_log_retention` | Retention in days for nginx access logs (default: 30) |
| `nginx_error_log_retention`  | Retention in days for nginx error logs (default: 90) |
| `system_log_retention`       | Retention in days for EC2 system logs (default: 90) |

## Outputs

`log_group_nginx_access_name`, `log_group_nginx_error_name`, `log_group_system_name`

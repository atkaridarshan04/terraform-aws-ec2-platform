output "log_group_nginx_access_name" {
  value = module.log_group_nginx_access.cloudwatch_log_group_name
    description = "Log group for Nginx Access Logs"
}

output "log_group_nginx_error_name" {
  value = module.log_group_nginx_error.cloudwatch_log_group_name
  description = "Log group for Nginx Error Logs"
}

output "log_group_system_name" {
  value = module.log_group_system.cloudwatch_log_group_name
  description = "Log group for system logs"
}

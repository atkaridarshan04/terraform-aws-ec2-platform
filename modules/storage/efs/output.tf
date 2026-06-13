# File System

output "arn" {
  description = "Amazon Resource Name of the file system"
  value       = module.efs.arn
}

output "id" {
  description = "The ID that identifies the file system (e.g., `fs-ccfc0d65`)"
  value       = module.efs.id
}

# Mount Target(s)
output "mount_targets" {
  description = "Map of mount targets created and their attributes"
  value       = module.efs.mount_targets
}

# Access Point(s)
output "access_points" {
  description = "Map of access points created and their attributes"
  value       = module.efs.access_points
}

# Replication Configuration
# output "replication_configuration_destination_file_system_id" {
#   description = "The file system ID of the replica"
#   value       = module.efs.replication_configuration_destination_file_system_id
# }
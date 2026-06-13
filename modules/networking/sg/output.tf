output "app_sg_id" {
    description = "App Security Group ID"
    value = module.app_sg.id
}

# output "db_sg_id" {
#     description = "Postgres DB Security Group ID"
#     value = module.db_sg.id
# }

output "efs_sg_id" {
    description = "EFS Security Group ID"
    value = module.efs_sg.id
}
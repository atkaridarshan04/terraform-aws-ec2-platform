variable "tags" {
    description = "Tags to apply to all resources"
    type =  map(string)
}

variable "db_sg_id" {
    description = "DB Security Group ID"
    type = string
}

variable "database_subnet_group" {
    description = "Database Subnet Group"
    type = string
}
variable "tags" {
    description = "Tags to apply to all resources"
    type =  map(string)
}

variable "vpc_id" {
    description = "VPC ID"  
    type = string
}
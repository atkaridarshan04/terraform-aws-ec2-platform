output "zone_id" {
  value = module.zone.route53_zone_zone_id[var.domain_name]
}

output "name_servers" {
  value = module.zone.route53_zone_name_servers[var.domain_name]
}
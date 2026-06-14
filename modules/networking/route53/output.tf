output "zone_id" {
  description = "Route53 hosted zone ID"
  value       = module.zone.route53_zone_zone_id[var.domain_name]
}

output "name_servers" {
  description = "Route53 nameservers to configure at the domain registrar"
  value       = module.zone.route53_zone_name_servers[var.domain_name]
}

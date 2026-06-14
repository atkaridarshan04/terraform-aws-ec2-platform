module "zone" {
  source  = "terraform-aws-modules/route53/aws//modules/zones"
  version = "~> 5.0"

  # WARNING:
  # Deleting this module will destroy the Route53 hosted zone
  # and generate new nameservers on recreation.
  # If recreated, update the registrar (GoDaddy) nameservers.

  zones = {
    (var.domain_name) = {
      comment = "Hosted zone for ${var.domain_name}"
    }
  }

  tags = var.tags
}
    
module "records" {
  source  = "terraform-aws-modules/route53/aws//modules/records"
  version = "~> 5.0"

  zone_id = module.zone.route53_zone_zone_id[var.domain_name]

  records = [
    {
      name = ""
      type = "A"

      alias = {
        name                   = var.alb_dns_name
        zone_id                = var.alb_zone_id
        evaluate_target_health = true
      }
    },

    {
      name = "www"
      type = "A"

      alias = {
        name                   = var.alb_dns_name
        zone_id                = var.alb_zone_id
        evaluate_target_health = true
      }
    }
  ]

  depends_on = [
    module.zone
  ]
}
locals {
  all_subdomains = [
    for service in var.lan_services : service.subdomain
  ]
}

resource "cloudflare_dns_record" "cname_records" {
  for_each = { for cname in local.all_subdomains : "${cname}.${var.main_domain.domain}" => cname }
  zone_id  = var.main_domain.zone_id
  name     = "${each.value}.${var.main_domain.domain}"
  ttl      = 1
  type     = "CNAME"
  content  = "${cloudflare_zero_trust_tunnel_cloudflared.main.id}.cfargotunnel.com"
  proxied  = true
}

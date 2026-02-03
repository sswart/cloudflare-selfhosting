terraform {
  required_version = "1.12.0"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }

  backend "local" {
    path = "terraform.tfstate"
  }
}

# Configure the Cloudflare Provider
provider "cloudflare" {
  #api token provided by environment variable CLOUDFLARE_API_TOKEN
}

locals {
  account_id = var.cloudflare_account_id
  domains    = [var.main_domain.domain]

  # Combine services from variable with manual entries
  ingress_rules = concat(
    flatten([
      for domain in local.domains : [
        for service in var.lan_services : {
          hostname       = "${service.subdomain}.${domain}"
          origin_request = {}
          service        = service.url
        }
      ]
    ]),
    [
      {
        origin_request = {}
        service        = "http_status:404"
      }
    ]
  )
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "main" {
  account_id = local.account_id
  name       = var.existing_tunnel_name
  config_src = "cloudflare"

  lifecycle {
    ignore_changes = [
      tunnel_secret # tunnel secret was previously generated outside terraform
    ]
  }
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "main" {
  account_id = local.account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.main.id
  config = {
    ingress = local.ingress_rules
  }
  source = "cloudflare"
}

resource "cloudflare_zero_trust_access_application" "lan_services" {
  for_each = { for service in var.lan_services : service.subdomain => service if service.policies_enabled }

  domain                     = "${each.value.subdomain}.${local.domains[0]}"
  type                       = "self_hosted"
  account_id                 = local.account_id
  name                       = each.value.name
  auto_redirect_to_identity  = false
  enable_binding_cookie      = false
  http_only_cookie_attribute = true
  options_preflight_bypass   = false

  app_launcher_visible = true
  destinations = [for domain in local.domains : {
    type = "public"
    uri  = "${each.value.subdomain}.${domain}"
  }]

  policies = concat(
    [
      {
        id         = cloudflare_zero_trust_access_policy.home_ip.id
        precedence = 1
      },
      {
        id         = cloudflare_zero_trust_access_policy.allow_trusted.id
        precedence = 2
      }
    ],
    each.value.service_auth_enabled ? [
      {
        id         = cloudflare_zero_trust_access_policy.service_auth.id
        precedence = 3
      }
    ] : []
  )

  session_duration = "24h"
}

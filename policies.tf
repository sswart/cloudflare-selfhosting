resource "cloudflare_zero_trust_access_policy" "home_ip" {
  count      = var.home_ip != null ? 1 : 0
  account_id = local.account_id
  name       = "ByPassHomeIP"
  decision   = "bypass"

  include = [{
    ip = {
      ip = var.home_ip
    }
  }]
  session_duration = "24h"
}

resource "cloudflare_zero_trust_access_policy" "allow_trusted" {
  account_id = local.account_id
  name       = "AllowTrusted"
  decision   = "allow"
  # This might seem silly, but this is the format that this api requires
  include = [for email in var.allowed_emails : {
    email = { email = email }
  }]
  session_duration = "24h"
}


resource "cloudflare_zero_trust_access_policy" "service_auth" {
  count      = length(var.existing_service_token_ids) > 0 ? 1 : 0
  account_id = local.account_id
  name       = "ServiceAuth"
  decision   = "non_identity"

  include = [for token_id in var.existing_service_token_ids : {
    service_token = {
      token_id = token_id
    }
  }]
  session_duration = "24h"
}

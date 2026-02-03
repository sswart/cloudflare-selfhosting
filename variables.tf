variable "lan_services" {
  description = "List of LAN services to expose via Cloudflare Tunnel"
  type = list(object({
    name                 = string
    url                  = string
    subdomain            = string
    policies_enabled     = optional(bool, true)
    service_auth_enabled = optional(bool, false)
  }))
}

variable "main_domain" {
  description = "The main domain to use for DNS records"
  type = object({
    zone_id = string
    domain  = string
  })
}

variable "cloudflare_account_id" {
  description = "Cloudflare Zero Trust Account ID"
  type        = string
}

variable "existing_tunnel_name" {
  description = "Name of an existing Cloudflare Tunnel to use"
  type        = string
}

variable "home_ip" {
  description = "Home IP address to bypass Zero Trust policies"
  type        = string
  default     = null
}

variable "allowed_emails" {
  description = "List of email addresses allowed to access the applications"
  type        = list(string)
  default     = []
}

variable "existing_service_token_ids" {
  description = "List of existing service token IDs for service authentication"
  type        = list(string)
  default     = []
}

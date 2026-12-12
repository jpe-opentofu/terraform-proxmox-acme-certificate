variable "proxmox_endpoint" {
  description = "Proxmox VE API endpoint supplied through TF_VAR_proxmox_endpoint."
  type        = string
}

variable "proxmox_api_token" {
  description = "Proxmox VE API token supplied through TF_VAR_proxmox_api_token."
  type        = string
  sensitive   = true
}

variable "route53_dns_plugin_data" {
  description = "Route 53 plugin credentials supplied through a secure input method."
  type        = map(string)
  sensitive   = true
}

variable "cloudflare_dns_plugin_data" {
  description = "Cloudflare plugin credentials supplied through a secure input method."
  type        = map(string)
  sensitive   = true
}

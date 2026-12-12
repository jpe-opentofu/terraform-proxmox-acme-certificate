variable "proxmox_endpoint" {
  description = "Proxmox VE API endpoint supplied through TF_VAR_proxmox_endpoint."
  type        = string
}

variable "proxmox_api_token" {
  description = "Proxmox VE API token supplied through TF_VAR_proxmox_api_token."
  type        = string
  sensitive   = true
}

variable "dns_plugin_data" {
  description = "DNS plugin credentials supplied through a secure input method."
  type        = map(string)
  sensitive   = true
}

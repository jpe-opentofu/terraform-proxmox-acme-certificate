variable "acme_account" {
  description = "ACME account."
  type = object({
    name          = string
    contact_email = string
    directory     = optional(string)
    tos           = string
  })
}

variable "dns_plugin_id" {
  description = "Proxmox ID for the DNS-01 challenge plugin."
  type        = string
}

variable "dns_plugin_api" {
  description = "DNS plugin API name supported by Proxmox VE."
  type        = string
}

variable "dns_plugin_data" {
  description = "Sensitive DNS plugin configuration, including any provider credentials."
  type        = map(string)
  sensitive   = true
}

variable "certificates" {
  description = "Certificates keyed by Proxmox node name, each with one or more domain names."
  type = map(object({
    domains = list(string)
  }))
  default = {}

  validation {
    condition     = alltrue([for certificate in values(var.certificates) : length(certificate.domains) > 0])
    error_message = "Each certificate must include at least one domain."
  }
}

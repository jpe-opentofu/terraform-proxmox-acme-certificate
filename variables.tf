variable "acme_account" {
  description = "Optional legacy ACME account used by node-keyed and named certificates."
  type = object({
    name          = string
    contact_email = string
    directory     = optional(string)
    tos           = string
  })
  default = null
}

variable "acme_accounts" {
  description = "ACME accounts keyed by account name."
  type = map(object({
    contact_email = string
    directory     = optional(string)
    tos           = string
  }))
  default = {}
}

variable "dns_plugin_id" {
  description = "Optional legacy Proxmox ID for the DNS-01 challenge plugin."
  type        = string
  default     = null
}

variable "dns_plugin_api" {
  description = "Legacy DNS plugin API name supported by Proxmox VE."
  type        = string
  default     = null
}

variable "dns_plugin_data" {
  description = "Sensitive legacy DNS plugin configuration, including any provider credentials."
  type        = map(string)
  sensitive   = true
  default     = {}
}

variable "dns_plugins" {
  description = "Sensitive DNS plugin configurations keyed by Proxmox plugin ID."
  type = map(object({
    api  = string
    data = map(string)
  }))
  sensitive = true
  default   = {}
}

variable "certificates" {
  description = "Legacy certificates keyed by Proxmox node name, each with one or more domain names."
  type = map(object({
    domains = list(string)
  }))
  default = {}

  validation {
    condition     = alltrue([for certificate in values(var.certificates) : length(certificate.domains) > 0])
    error_message = "Each certificate must include at least one domain."
  }
}

variable "named_certificates" {
  description = "Certificates keyed by certificate name. The first domain is the primary domain."
  type = map(object({
    node_name  = string
    domains    = list(string)
    account    = optional(string)
    dns_plugin = optional(string)
  }))
  default = {}

  validation {
    condition     = alltrue([for certificate in values(var.named_certificates) : length(certificate.domains) > 0])
    error_message = "Each named certificate must include at least one domain."
  }
}

output "named_certificates" {
  description = "Configured named Proxmox certificate metadata."
  value       = module.acme_certificate.named_certificates
}

output "acme_accounts" {
  description = "Configured ACME account IDs."
  value       = module.acme_certificate.acme_accounts
}

output "dns_plugins" {
  description = "Configured DNS plugin IDs."
  value       = module.acme_certificate.dns_plugins
}

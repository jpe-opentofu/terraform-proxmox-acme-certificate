output "acme_account" {
  description = "Configured legacy ACME account details, or null when none is configured."
  value = var.acme_account == null ? null : {
    name          = proxmox_acme_account.account[0].name
    contact_email = proxmox_acme_account.account[0].contact
    directory     = proxmox_acme_account.account[0].directory
  }
}

output "acme_accounts" {
  description = "Configured ACME accounts keyed by account name."
  value = {
    for name, account in proxmox_acme_account.accounts : name => {
      name          = account.name
      contact_email = account.contact
      directory     = account.directory
    }
  }
}

output "dns_plugin" {
  description = "Configured legacy DNS challenge plugin identity, or null when none is configured."
  value = var.dns_plugin_id == null ? null : {
    id  = proxmox_acme_dns_plugin.dns_plugin[0].plugin
    api = proxmox_acme_dns_plugin.dns_plugin[0].api
  }
}

output "dns_plugins" {
  description = "Configured DNS challenge plugin IDs keyed by plugin ID."
  value       = { for id, plugin in proxmox_acme_dns_plugin.plugins : id => plugin.plugin }
}

output "certificates" {
  description = "Configured legacy Proxmox node certificates and their issuance metadata."
  value = {
    for node_name, certificate in proxmox_acme_certificate.certificates : node_name => {
      node_name   = certificate.node_name
      account     = certificate.account
      domains     = [for domain in certificate.domains : domain.domain]
      issuer      = certificate.issuer
      subject     = certificate.subject
      fingerprint = certificate.fingerprint
      not_after   = certificate.not_after
    }
  }
}

output "named_certificates" {
  description = "Configured named Proxmox certificates and their issuance metadata."
  value = {
    for name, certificate in proxmox_acme_certificate.named : name => {
      node_name   = certificate.node_name
      account     = certificate.account
      domains     = [for domain in certificate.domains : domain.domain]
      issuer      = certificate.issuer
      subject     = certificate.subject
      fingerprint = certificate.fingerprint
      not_after   = certificate.not_after
    }
  }
}

output "acme_account" {
  description = "Configured ACME account details."
  value = {
    name          = proxmox_acme_account.account.name
    contact_email = proxmox_acme_account.account.contact
    directory     = proxmox_acme_account.account.directory
  }
}

output "dns_plugin" {
  description = "Configured DNS challenge plugin identity."
  value = {
    id  = proxmox_acme_dns_plugin.dns_plugin.plugin
    api = proxmox_acme_dns_plugin.dns_plugin.api
  }
}

output "certificates" {
  description = "Configured Proxmox node certificates and their issuance metadata."
  value = {
    for node_name, certificate in proxmox_acme_certificate.certificates : node_name => {
      node_name   = certificate.node_name
      domains     = [for domain in certificate.domains : domain.domain]
      issuer      = certificate.issuer
      fingerprint = certificate.fingerprint
      not_after   = certificate.not_after
    }
  }
}

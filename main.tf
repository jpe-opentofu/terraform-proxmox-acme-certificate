locals {
  acme_directory = coalesce(
    var.acme_account.directory,
    "https://acme-v02.api.letsencrypt.org/directory"
  )
}

resource "proxmox_acme_account" "account" {
  name      = var.acme_account.name
  contact   = var.acme_account.contact_email
  directory = local.acme_directory
  tos       = var.acme_account.tos

  lifecycle {
    ignore_changes = [tos]
  }
}

resource "proxmox_acme_dns_plugin" "dns_plugin" {
  plugin = var.dns_plugin_id
  api    = var.dns_plugin_api
  data   = var.dns_plugin_data
}

resource "proxmox_acme_certificate" "certificates" {
  for_each = var.certificates

  node_name = each.key
  account   = proxmox_acme_account.account.name

  domains = [
    for domain in each.value.domains : {
      domain = domain
      plugin = proxmox_acme_dns_plugin.dns_plugin.plugin
    }
  ]
}

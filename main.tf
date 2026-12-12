moved {
  from = proxmox_acme_account.account
  to   = proxmox_acme_account.account[0]
}

moved {
  from = proxmox_acme_dns_plugin.dns_plugin
  to   = proxmox_acme_dns_plugin.dns_plugin[0]
}

locals {
  default_acme_directory = "https://acme-v02.api.letsencrypt.org/directory"

  named_certificates = {
    for name, certificate in var.named_certificates : name => {
      node_name  = certificate.node_name
      domains    = certificate.domains
      account    = certificate.account != null ? certificate.account : (var.acme_account == null ? null : var.acme_account.name)
      dns_plugin = certificate.dns_plugin != null ? certificate.dns_plugin : var.dns_plugin_id
    }
  }
}

resource "proxmox_acme_account" "account" {
  count = var.acme_account == null ? 0 : 1

  name      = var.acme_account.name
  contact   = var.acme_account.contact_email
  directory = coalesce(var.acme_account.directory, local.default_acme_directory)
  tos       = var.acme_account.tos

  lifecycle {
    ignore_changes = [tos]
  }
}

resource "proxmox_acme_account" "accounts" {
  for_each = var.acme_accounts

  name      = each.key
  contact   = each.value.contact_email
  directory = coalesce(each.value.directory, local.default_acme_directory)
  tos       = each.value.tos

  lifecycle {
    ignore_changes = [tos]
  }
}

resource "proxmox_acme_dns_plugin" "dns_plugin" {
  count = var.dns_plugin_id == null ? 0 : 1

  plugin = var.dns_plugin_id
  api    = var.dns_plugin_api
  data   = var.dns_plugin_data
}

resource "proxmox_acme_dns_plugin" "plugins" {
  for_each = nonsensitive(var.dns_plugins)

  plugin = each.key
  api    = each.value.api
  data   = sensitive(each.value.data)
}

resource "proxmox_acme_certificate" "certificates" {
  for_each = var.certificates

  node_name = each.key
  account   = var.acme_account == null ? "" : proxmox_acme_account.account[0].name

  domains = [
    for domain in each.value.domains : {
      domain = domain
      plugin = var.dns_plugin_id == null ? "" : proxmox_acme_dns_plugin.dns_plugin[0].plugin
    }
  ]

  lifecycle {
    precondition {
      condition     = var.acme_account != null
      error_message = "Legacy certificates require acme_account to be configured."
    }

    precondition {
      condition     = var.dns_plugin_id != null
      error_message = "Legacy certificates require dns_plugin_id to be configured."
    }
  }
}

resource "proxmox_acme_certificate" "named" {
  for_each = local.named_certificates

  node_name = each.value.node_name
  account   = each.value.account

  domains = [
    for domain in each.value.domains : {
      domain = domain
      plugin = each.value.dns_plugin
    }
  ]

  lifecycle {
    precondition {
      condition = (
        each.value.account != null &&
        (contains(keys(var.acme_accounts), each.value.account) || (
          var.acme_account != null && each.value.account == var.acme_account.name
        ))
      )
      error_message = "Each named certificate must resolve to an account in acme_accounts or the singular acme_account."
    }

    precondition {
      condition = (
        each.value.dns_plugin != null &&
        (contains(keys(nonsensitive(var.dns_plugins)), each.value.dns_plugin) || (
          var.dns_plugin_id != null && each.value.dns_plugin == var.dns_plugin_id
        ))
      )
      error_message = "Each named certificate must resolve to a plugin in dns_plugins or the singular dns_plugin_id."
    }
  }

  depends_on = [
    proxmox_acme_account.account,
    proxmox_acme_account.accounts,
    proxmox_acme_dns_plugin.dns_plugin,
    proxmox_acme_dns_plugin.plugins,
  ]
}

# Mirrors the input shape of a stack that manages several ACME accounts, DNS
# plugins and named certificates (several per node), with example values.
mock_provider "proxmox" {}

variables {
  acme_accounts = {
    production = {
      contact_email = "admin@example.com"
      directory     = "https://acme-v02.api.letsencrypt.org/directory"
      tos           = "https://example.com/acme-terms"
    }
    staging = {
      contact_email = "admin@example.com"
      directory     = "https://acme-staging-v02.api.letsencrypt.org/directory"
      tos           = "https://example.com/acme-terms"
    }
  }
  dns_plugins = {
    example-dns-a = { api = "aws", data = { AWS_ACCESS_KEY_ID = "x" } }
    example-dns-b = { api = "cf", data = { CF_Token = "x" } }
  }
  named_certificates = {
    node-ui = {
      node_name  = "pve1"
      domains    = ["pve1.example.com"]
      account    = "production"
      dns_plugin = "example-dns-a"
    }
    app-one = {
      node_name  = "pve1"
      domains    = ["app.example.com", "app-alt.example.com"]
      account    = "staging"
      dns_plugin = "example-dns-b"
    }
  }
}

run "consumer_shape_creates_matching_resources" {
  command = apply

  assert {
    condition = (
      length(proxmox_acme_account.accounts) == 2 &&
      length(proxmox_acme_dns_plugin.plugins) == 2 &&
      length(proxmox_acme_certificate.named) == 2 &&
      length(proxmox_acme_account.account) == 0 &&
      length(proxmox_acme_dns_plugin.dns_plugin) == 0 &&
      length(proxmox_acme_certificate.certificates) == 0
    )
    error_message = "Only the keyed accounts, plugins and named certificates should be created."
  }

  assert {
    condition = (
      proxmox_acme_certificate.named["node-ui"].node_name == "pve1" &&
      proxmox_acme_certificate.named["app-one"].node_name == "pve1" &&
      proxmox_acme_certificate.named["node-ui"].account == "production" &&
      proxmox_acme_certificate.named["app-one"].account == "staging"
    )
    error_message = "Two certificates on one node must keep their own accounts."
  }

  assert {
    condition = (
      [for d in proxmox_acme_certificate.named["app-one"].domains : d.domain] == ["app.example.com", "app-alt.example.com"] &&
      alltrue([for d in proxmox_acme_certificate.named["app-one"].domains : d.plugin == "example-dns-b"]) &&
      alltrue([for d in proxmox_acme_certificate.named["node-ui"].domains : d.plugin == "example-dns-a"])
    )
    error_message = "Each certificate must keep its domain order and use its own DNS plugin for every domain."
  }

  assert {
    condition = (
      proxmox_acme_account.accounts["staging"].directory == "https://acme-staging-v02.api.letsencrypt.org/directory" &&
      proxmox_acme_dns_plugin.plugins["example-dns-b"].api == "cf"
    )
    error_message = "Accounts and plugins must keep their own directory and API."
  }

  assert {
    condition = (
      keys(output.named_certificates) == ["app-one", "node-ui"] &&
      output.named_certificates["app-one"].account == "staging" &&
      output.named_certificates["app-one"].domains == ["app.example.com", "app-alt.example.com"] &&
      alltrue([for c in values(output.named_certificates) : can(c.subject) && can(c.issuer) && can(c.not_after)])
    )
    error_message = "The named_certificates output must carry account, domains, subject, issuer and expiry per certificate."
  }
}

run "rejects_unknown_account" {
  command = plan

  variables {
    named_certificates = {
      broken = {
        node_name  = "pve1"
        domains    = ["broken.example.com"]
        account    = "missing"
        dns_plugin = "example-dns-a"
      }
    }
  }

  expect_failures = [proxmox_acme_certificate.named]
}

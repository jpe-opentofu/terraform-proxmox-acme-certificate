mock_provider "proxmox" {}

run "configures_acme_account" {
  command = plan

  variables {
    acme_account = {
      name          = "example-account"
      contact_email = "admin@example.com"
      tos           = "https://example.com/acme-terms"
    }
    dns_plugin_id   = "example-route53"
    dns_plugin_api  = "aws"
    dns_plugin_data = { AWS_ACCESS_KEY_ID = "placeholder" }
    certificates    = {}
  }

  assert {
    condition = (
      proxmox_acme_account.account[0].name == "example-account" &&
      proxmox_acme_account.account[0].contact == "admin@example.com" &&
      proxmox_acme_account.account[0].directory == "https://acme-v02.api.letsencrypt.org/directory"
    )
    error_message = "The ACME account should use the configured name and contact and default to production."
  }
}

run "configures_dns_plugin" {
  command = plan

  variables {
    acme_account = {
      name          = "example-account"
      contact_email = "admin@example.com"
      tos           = "https://example.com/acme-terms"
    }
    dns_plugin_id   = "example-route53"
    dns_plugin_api  = "aws"
    dns_plugin_data = { AWS_ACCESS_KEY_ID = "placeholder" }
    certificates    = {}
  }

  assert {
    condition = (
      proxmox_acme_dns_plugin.dns_plugin[0].plugin == "example-route53" &&
      proxmox_acme_dns_plugin.dns_plugin[0].api == "aws"
    )
    error_message = "The DNS plugin resource should use the configured plugin ID and API name."
  }
}

run "keeps_dns_plugin_data_sensitive" {
  command = plan

  variables {
    acme_account = {
      name          = "example-account"
      contact_email = "admin@example.com"
      tos           = "https://example.com/acme-terms"
    }
    dns_plugin_id   = "example-route53"
    dns_plugin_api  = "aws"
    dns_plugin_data = { AWS_ACCESS_KEY_ID = "placeholder" }
    certificates    = {}
  }

  assert {
    condition     = issensitive(var.dns_plugin_data)
    error_message = "DNS plugin data must remain marked sensitive."
  }
}

run "maps_node_names_and_domains_to_certificates" {
  command = plan

  variables {
    acme_account = {
      name          = "example-account"
      contact_email = "admin@example.com"
      tos           = "https://example.com/acme-terms"
    }
    dns_plugin_id   = "example-route53"
    dns_plugin_api  = "aws"
    dns_plugin_data = { AWS_ACCESS_KEY_ID = "placeholder" }
    certificates = {
      node1 = {
        domains = ["example.com", "example.net"]
      }
    }
  }

  assert {
    condition = (
      proxmox_acme_certificate.certificates["node1"].node_name == "node1" &&
      [for domain in proxmox_acme_certificate.certificates["node1"].domains : domain.domain] == ["example.com", "example.net"] &&
      alltrue([for domain in proxmox_acme_certificate.certificates["node1"].domains : domain.plugin == "example-route53"])
    )
    error_message = "Each certificate should use its node key and validate all domains through the configured plugin."
  }
}

run "rejects_certificates_without_domains" {
  command = plan

  variables {
    acme_account = {
      name          = "example-account"
      contact_email = "admin@example.com"
      tos           = "https://example.com/acme-terms"
    }
    dns_plugin_id   = "example-route53"
    dns_plugin_api  = "aws"
    dns_plugin_data = { AWS_ACCESS_KEY_ID = "placeholder" }
    certificates = {
      node1 = {
        domains = []
      }
    }
  }

  expect_failures = [var.certificates]
}

module "acme_certificate" {
  source = "../../"

  acme_accounts = {
    example-account-one = {
      contact_email = "one@example.com"
      tos           = "https://example.com/acme-terms"
    }
    example-account-two = {
      contact_email = "two@example.com"
      tos           = "https://example.com/acme-terms"
    }
  }

  dns_plugins = {
    example-route53 = {
      api  = "aws"
      data = var.route53_dns_plugin_data
    }
    example-cloudflare = {
      api  = "cloudflare"
      data = var.cloudflare_dns_plugin_data
    }
  }

  named_certificates = {
    example-web = {
      node_name  = "node1"
      domains    = ["web.example.com", "www.example.com"]
      account    = "example-account-one"
      dns_plugin = "example-route53"
    }
    example-api = {
      node_name  = "node1"
      domains    = ["api.example.com"]
      account    = "example-account-two"
      dns_plugin = "example-cloudflare"
    }
    example-status = {
      node_name  = "node1"
      domains    = ["status.example.com"]
      account    = "example-account-one"
      dns_plugin = "example-cloudflare"
    }
  }
}

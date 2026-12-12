module "acme_certificate" {
  source = "../../"

  acme_account = {
    name          = "example-account"
    contact_email = "admin@example.com"
    tos           = "https://example.com/acme-terms"
  }

  dns_plugin_id   = "example-route53"
  dns_plugin_api  = "aws"
  dns_plugin_data = var.dns_plugin_data

  certificates = {
    node1 = {
      domains = ["example.com"]
    }
  }
}

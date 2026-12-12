# Proxmox ACME Certificate Module

This module configures a Proxmox VE ACME account and DNS-01 plugin, then
manages certificates for Proxmox nodes with the `bpg/proxmox` provider.

The caller configures the Proxmox provider. This module declares the provider
source and minimum version, but contains no provider configuration block.

The module owns node certificates. It does not copy certificates to guests or
run guest reload commands.

## Usage

```hcl
provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = var.proxmox_api_token
}

module "acme_certificate" {
  source = "git::https://github.com/jpe-opentofu/terraform-proxmox-acme-certificate.git?ref=v0"

  acme_account = {
    name          = "example-account"
    contact_email = "admin@example.com"
    tos           = "https://example.com/acme-terms"
  }

  dns_plugin_id  = "example-route53"
  dns_plugin_api = "aws"
  dns_plugin_data = var.dns_plugin_data

  certificates = {
    node1 = {
      domains = ["example.com", "example.net"]
    }
  }
}
```

Supply provider credentials and DNS plugin credentials through sensitive
variables or another secret input method. Do not commit credential values.

## Prerequisites

- Proxmox VE with cluster-level ACME support.
- A DNS-01 plugin supported by Proxmox VE.
- An ACME account contact email and Terms of Service URL.

See [examples/basic](examples/basic) and [examples/complete](examples/complete)
for complete root module configurations.

## Inputs and outputs

The `acme_account.directory` field is optional. When omitted, the module uses
the Let's Encrypt production directory.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| terraform | >= 1.6 |
| proxmox | >= 0.125.0 |

## Providers

| Name | Version |
| ---- | ------- |
| proxmox | >= 0.125.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [proxmox_acme_account.account](https://registry.terraform.io/providers/bpg/proxmox/latest/docs/resources/acme_account) | resource |
| [proxmox_acme_certificate.certificates](https://registry.terraform.io/providers/bpg/proxmox/latest/docs/resources/acme_certificate) | resource |
| [proxmox_acme_dns_plugin.dns_plugin](https://registry.terraform.io/providers/bpg/proxmox/latest/docs/resources/acme_dns_plugin) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| acme\_account | ACME account. | ```object({ name = string contact_email = string directory = optional(string) tos = string })``` | n/a | yes |
| dns\_plugin\_api | DNS plugin API name supported by Proxmox VE. | `string` | n/a | yes |
| dns\_plugin\_data | Sensitive DNS plugin configuration, including any provider credentials. | `map(string)` | n/a | yes |
| dns\_plugin\_id | Proxmox ID for the DNS-01 challenge plugin. | `string` | n/a | yes |
| certificates | Certificates keyed by Proxmox node name, each with one or more domain names. | ```map(object({ domains = list(string) }))``` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| acme\_account | Configured ACME account details. |
| certificates | Configured Proxmox node certificates and their issuance metadata. |
| dns\_plugin | Configured DNS challenge plugin identity. |
<!-- END_TF_DOCS -->

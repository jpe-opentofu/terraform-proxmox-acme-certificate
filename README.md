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

## Named certificates

The legacy `acme_account`, `dns_plugin_id`, `dns_plugin_api`,
`dns_plugin_data`, and node-keyed `certificates` inputs remain available.
They are optional when using the named inputs. Existing node-keyed
certificates continue to use the singular account and DNS plugin. The legacy
account and DNS plugin state addresses move to index `[0]` when supplied, so
existing state is migrated without replacing those resources.

Use `acme_accounts` and `dns_plugins` to configure multiple accounts and DNS
providers. DNS plugin data is sensitive and is never included in outputs.
`named_certificates` is keyed by certificate name; each entry selects a node,
lists domains (the first domain is primary), and may select its account and DNS
plugin. If `account` or `dns_plugin` is omitted, the corresponding singular
input is used. Every named certificate must resolve to a configured account
and DNS plugin and include at least one domain.

```hcl
module "acme_certificate" {
  source = "git::https://github.com/jpe-opentofu/terraform-proxmox-acme-certificate.git?ref=v0"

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
```

See [examples/named-certificates](examples/named-certificates) for a complete
module configuration. The module manages Proxmox certificates only; delivery
to guests remains the consumer's responsibility.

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

The following requirements are needed by this module:

- terraform (>= 1.6)

- proxmox (>= 0.125.0)

## Providers

The following providers are used by this module:

- proxmox (>= 0.125.0)

## Modules

No modules.

## Resources

The following resources are used by this module:

- [proxmox_acme_account.account](https://registry.terraform.io/providers/bpg/proxmox/latest/docs/resources/acme_account) (resource)
- [proxmox_acme_account.accounts](https://registry.terraform.io/providers/bpg/proxmox/latest/docs/resources/acme_account) (resource)
- [proxmox_acme_certificate.certificates](https://registry.terraform.io/providers/bpg/proxmox/latest/docs/resources/acme_certificate) (resource)
- [proxmox_acme_certificate.named](https://registry.terraform.io/providers/bpg/proxmox/latest/docs/resources/acme_certificate) (resource)
- [proxmox_acme_dns_plugin.dns_plugin](https://registry.terraform.io/providers/bpg/proxmox/latest/docs/resources/acme_dns_plugin) (resource)
- [proxmox_acme_dns_plugin.plugins](https://registry.terraform.io/providers/bpg/proxmox/latest/docs/resources/acme_dns_plugin) (resource)

## Required Inputs

No required inputs.

## Optional Inputs

The following input variables are optional (have default values):

### acme\_account

Description: Optional legacy ACME account used by node-keyed and named certificates.

Type:

```hcl
object({
    name          = string
    contact_email = string
    directory     = optional(string)
    tos           = string
  })
```

Default: `null`

### acme\_accounts

Description: ACME accounts keyed by account name.

Type:

```hcl
map(object({
    contact_email = string
    directory     = optional(string)
    tos           = string
  }))
```

Default: `{}`

### certificates

Description: Legacy certificates keyed by Proxmox node name, each with one or more domain names.

Type:

```hcl
map(object({
    domains = list(string)
  }))
```

Default: `{}`

### dns\_plugin\_api

Description: Legacy DNS plugin API name supported by Proxmox VE.

Type: `string`

Default: `null`

### dns\_plugin\_data

Description: Sensitive legacy DNS plugin configuration, including any provider credentials.

Type: `map(string)`

Default: `{}`

### dns\_plugin\_id

Description: Optional legacy Proxmox ID for the DNS-01 challenge plugin.

Type: `string`

Default: `null`

### dns\_plugins

Description: Sensitive DNS plugin configurations keyed by Proxmox plugin ID.

Type:

```hcl
map(object({
    api  = string
    data = map(string)
  }))
```

Default: `{}`

### named\_certificates

Description: Certificates keyed by certificate name. The first domain is the primary domain.

Type:

```hcl
map(object({
    node_name  = string
    domains    = list(string)
    account    = optional(string)
    dns_plugin = optional(string)
  }))
```

Default: `{}`

## Outputs

The following outputs are exported:

### acme\_account

Description: Configured legacy ACME account details, or null when none is configured.

### acme\_accounts

Description: Configured ACME accounts keyed by account name.

### certificates

Description: Configured legacy Proxmox node certificates and their issuance metadata.

### dns\_plugin

Description: Configured legacy DNS challenge plugin identity, or null when none is configured.

### dns\_plugins

Description: Configured DNS challenge plugin IDs keyed by plugin ID.

### named\_certificates

Description: Configured named Proxmox certificates and their issuance metadata.
<!-- END_TF_DOCS -->

output "certificates" {
  description = "Configured Proxmox node certificate metadata."
  value       = module.acme_certificate.certificates
}

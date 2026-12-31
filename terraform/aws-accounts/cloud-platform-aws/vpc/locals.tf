locals {
  # Route 53 Resolver DNS Firewall, applied to the live-1 VPC only.
  dns_firewall_enabled = terraform.workspace == "live-1"

  # Tunnelling service domains not used by the platform. Lookups return NXDOMAIN.
  dns_firewall_blocked_domains = [
    "pinggy.io",
    "*.pinggy.io",
    "pinggy.net",
    "*.pinggy.net",
    "pinggy.link",
    "*.pinggy.link",
    "pinggy-free.link",
    "*.pinggy-free.link",
  ]
}

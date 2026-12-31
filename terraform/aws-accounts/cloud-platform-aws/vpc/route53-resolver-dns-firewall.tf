##################################
# Route 53 Resolver DNS Firewall #
##################################

# Fail open, so a DNS Firewall fault never stops name resolution in the VPC.
resource "aws_route53_resolver_firewall_config" "this" {
  count = local.dns_firewall_enabled ? 1 : 0

  resource_id        = module.vpc.vpc_id
  firewall_fail_open = "ENABLED"
}

resource "aws_route53_resolver_firewall_domain_list" "blocked_tunnelling" {
  count = local.dns_firewall_enabled ? 1 : 0

  name    = "${local.vpc_name}-blocked-tunnelling-domains"
  domains = local.dns_firewall_blocked_domains
}

resource "aws_route53_resolver_firewall_rule_group" "this" {
  count = local.dns_firewall_enabled ? 1 : 0

  name = "${local.vpc_name}-dns-firewall"
}

resource "aws_route53_resolver_firewall_rule" "block_tunnelling" {
  count = local.dns_firewall_enabled ? 1 : 0

  name                    = "block-tunnelling-domains"
  action                  = "BLOCK"
  block_response          = "NXDOMAIN"
  firewall_domain_list_id = aws_route53_resolver_firewall_domain_list.blocked_tunnelling[0].id
  firewall_rule_group_id  = aws_route53_resolver_firewall_rule_group.this[0].id
  priority                = 100
}

resource "aws_route53_resolver_firewall_rule_group_association" "this" {
  count = local.dns_firewall_enabled ? 1 : 0

  name                   = "${local.vpc_name}-dns-firewall"
  firewall_rule_group_id = aws_route53_resolver_firewall_rule_group.this[0].id
  priority               = 110
  vpc_id                 = module.vpc.vpc_id
}

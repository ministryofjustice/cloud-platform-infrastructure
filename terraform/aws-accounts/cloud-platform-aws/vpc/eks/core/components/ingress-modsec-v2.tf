module "modsec_ingress_controllers_v2" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-ingress-controller?ref=3.5.3"

  replica_count            = terraform.workspace == "live" ? "12" : "3"
  controller_name          = "modsec-v2"
  cluster_domain_name      = data.terraform_remote_state.cluster.outputs.cluster_domain_name
  is_live_cluster          = lookup(local.prod_workspace, terraform.workspace, false)
  live1_cert_dns_name      = lookup(local.live1_cert_dns_name, terraform.workspace, "")
  proxy_response_buffering = "on"
  enable_anti_affinity     = terraform.workspace == "live" ? true : false
  enable_modsec            = true
  is_non_prod_modsec       = true # this one is to allow we can create a new config without clash, we should remove this when we remove this after deprecating the v1 to prevent confusion
  enable_owasp             = true
  enable_latest_tls        = true
  memory_requests          = lookup(local.live_workspace, terraform.workspace, false) ? "4Gi" : "512Mi"
  memory_limits            = lookup(local.live_workspace, terraform.workspace, false) ? "20Gi" : "2Gi"
  enable_chainguard        = true

  opensearch_app_logs_host     = lookup(var.opensearch_app_host_map, terraform.workspace, "placeholder-opensearch")
  opensearch_modsec_audit_host = lookup(var.elasticsearch_modsec_audit_hosts_maps, terraform.workspace, "placeholder-elasticsearch")
  cluster                      = terraform.workspace
  fluent_bit_version           = "4.0.2-amd64"

  default_tags = local.default_tags

  # Required variables for tags in S3-Bucket submodule
  business_unit = local.default_tags["business-unit"]
  application   = local.default_tags["application"]
  is_production = local.default_tags["is-production"]
  team_name     = local.default_tags["owner"]

  depends_on = [module.ingress_controllers_v1]
}

module "modsec_ingress_controllers_v2_validator" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-ingress-validation-controller?ref=0.2.0"

  replica_count      = "3"
  controller_name    = "modsec-v2"
  memory_requests    = "2Gi"
  memory_limits      = "4Gi"
  cpu_requests       = "100m"
  cpu_limits         = "500m"
  cluster            = terraform.workspace
  enable_modsec      = true
  enable_owasp       = true
  validator_registry = "754256621582.dkr.ecr.eu-west-2.amazonaws.com"
  validator_image    = "webops/cloud-platform-terraform-ingress-validation-controller"
  validator_tag      = "7cc888ab5add80f12f3bfb6ca25a8699200ecf4c"
  validator_digest   = "sha256:6ea0cfcca67b80d3bb43d29dcc07ecbd42cb7d738a7834bfe8844c13e96a6dff"

  default_tags = local.default_tags

  depends_on = [module.ingress_controllers_v1]
}

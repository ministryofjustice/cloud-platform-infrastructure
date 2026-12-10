module "non_prod_ingress_controllers_v1" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-ingress-controller?ref=3.5.3"
  count  = terraform.workspace == "live" ? 1 : 0

  replica_count            = "15"
  controller_name          = "default-non-prod"
  enable_cross_zone_lb     = false
  enable_anti_affinity     = terraform.workspace == "live" ? true : false
  upstream_keepalive_time  = "120s"
  enable_latest_tls        = true
  proxy_response_buffering = "on"
  cluster_domain_name      = data.terraform_remote_state.cluster.outputs.cluster_domain_name
  is_live_cluster          = lookup(local.prod_workspace, terraform.workspace, false)
  live1_cert_dns_name      = lookup(local.live1_cert_dns_name, terraform.workspace, "")
  enable_chainguard        = true

  enable_external_dns_annotation = false // this creates the wildcards in external dns

  memory_requests = "10Gi"
  memory_limits   = "10Gi"

  default_tags = local.default_tags

  depends_on = [
    module.label_pods_controller
  ]
}

module "default_non_prod_ingress_controllers_validator" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-ingress-validation-controller?ref=0.2.0"
  count  = terraform.workspace == "live" ? 1 : 0

  replica_count      = "3"
  controller_name    = "default-non-prod"
  memory_requests    = "2Gi"
  memory_limits      = "4Gi"
  cpu_requests       = "100m"
  cpu_limits         = "500m"
  cluster            = terraform.workspace
  validator_registry = "754256621582.dkr.ecr.eu-west-2.amazonaws.com"
  validator_image    = "webops/cloud-platform-terraform-ingress-validation-controller"
  validator_tag      = "7cc888ab5add80f12f3bfb6ca25a8699200ecf4c"
  validator_digest   = "sha256:6ea0cfcca67b80d3bb43d29dcc07ecbd42cb7d738a7834bfe8844c13e96a6dff"

  default_tags = local.default_tags

  depends_on = [module.ingress_controllers_v1]
}

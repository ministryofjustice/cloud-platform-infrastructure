## Fixed public IPs for the default Gateway NLB.
# Kept outside the module so they survive the Gateway/NLB being re-created.
# One per public subnet/AZ the NLB uses; only applied when the NLB is created.
resource "aws_eip" "gateway_default" {
  for_each = toset(["a", "b", "c"])
  domain   = "vpc"

  tags = merge(local.default_tags, {
    Name = "${terraform.workspace}-envoy-default-eu-west-2${each.key}"
  })
}

# Deleting the Gateway is asynchronous: the NLB holding these EIPs is torn down
# afterwards, and AWS refuses to disassociate an EIP from an NLB's network
# interface. On destroy, wait until the EIPs are released before Terraform
# destroys them. The module takes its EIP IDs from here so it is destroyed first.
resource "null_resource" "gateway_default_eip_release_wait" {
  triggers = {
    allocation_ids = join(" ", [for eip in aws_eip.gateway_default : eip.allocation_id])
  }

  provisioner "local-exec" {
    when    = destroy
    command = <<-EOT
      for i in $(seq 1 60); do
        associated=$(aws ec2 describe-addresses --region eu-west-2 --allocation-ids ${self.triggers.allocation_ids} --query 'length(Addresses[?AssociationId])' --output text 2>/dev/null) || exit 0
        [ "$associated" = "0" ] && exit 0
        echo "Waiting for the gateway NLB to release its EIPs ($associated still associated)"
        sleep 10
      done
      echo "Timed out after 10 minutes waiting for the gateway NLB to release its EIPs" >&2
      exit 1
    EOT
  }
}

module "gateway_api_default" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-gateway-api?ref=1.1.1"

  gateway_name        = "default"
  cluster_base_domain = data.terraform_remote_state.cluster.outputs.cluster_domain_name
  is_live_cluster     = lookup(local.prod_workspace, terraform.workspace, false)
  live1_cert_dns_name = lookup(local.live1_cert_dns_name, terraform.workspace, "")
  lb_name_prefix      = terraform.workspace
  enable_coraza       = true
  eip_allocation_ids  = split(" ", null_resource.gateway_default_eip_release_wait.triggers.allocation_ids)

  enable_anti_affinity = terraform.workspace == "live" ? true : false

  envoy_proxy_replicas = terraform.workspace == "live" ? 3 : 2
  memory_requests      = lookup(local.live_workspace, terraform.workspace, false) ? "1Gi" : "512Mi"
  memory_limits        = lookup(local.live_workspace, terraform.workspace, false) ? "2Gi" : "1Gi"

  default_tags = local.default_tags
}

# Shield advanced protection for the Gateway NLB EIPs

data "aws_caller_identity" "gateway_shield" {}

data "aws_region" "gateway_shield" {}

data "aws_partition" "gateway_shield" {}

resource "aws_shield_protection" "gateway_default" {
  for_each = aws_eip.gateway_default

  name = "${terraform.workspace}-envoy-default-eu-west-2${each.key}"
  resource_arn = format(
    "arn:%s:ec2:%s:%s:eip-allocation/%s",
    data.aws_partition.gateway_shield.partition,
    data.aws_region.gateway_shield.name,
    data.aws_caller_identity.gateway_shield.account_id,
    each.value.id
  )

  tags = local.default_tags
}
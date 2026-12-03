####################################################
# SSM Parameters for infrastructure/account layer #
####################################################

locals {
  ssm_parameters = [
    "cortex_xsiam_endpoint"
  ]
}

# Account SSM Parameters creation
resource "aws_ssm_parameter" "account" {
  for_each = toset(local.ssm_parameters)

  name        = "/cloud-platform/infrastructure/account/${each.value}"
  type        = "SecureString"
  value       = "PLACEHOLDER"
  description = "infrastructure/account terraform secret: ${each.value}"

  overwrite = true

  lifecycle {
    ignore_changes = [value]
  }
}

# Data blocks for SSM parameter lookup in all workspaces
data "aws_ssm_parameter" "account" {
  for_each = toset(local.ssm_parameters)

  name = "/cloud-platform/infrastructure/account/${each.value}"

}

# SSM parameter for Chainguard docker registry credentials
resource "aws_ssm_parameter" "chainguard_registry_credentials" {
  name        = "/cloud-platform/infrastructure/account/chainguard_registry_credentials"
  type        = "SecureString"
  value       = "PLACEHOLDER"
  description = "infrastructure/account terraform secret: chainguard_registry_credentials"

  overwrite = true
  lifecycle {
    ignore_changes = [value]
  }
}

# Lets the ingress validation controller's GitHub Actions role (created by
# module.ecr_credentials_ingress_validator in ecr.tf) read the Chainguard
# credential, so its image build can pull the Chainguard base image.
resource "aws_iam_role_policy" "ingress_validator_ci_chainguard_read" {
  name = "read-chainguard-registry-credentials"
  role = "cloud-platform-ecr-61a2a48bf562a510-github"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["ssm:GetParameter"]
      Resource = aws_ssm_parameter.chainguard_registry_credentials.arn
    }]
  })
}

# SSM parameter for DockerHub registry credentials
resource "aws_ssm_parameter" "dockerhub_credentials" {
  name        = "/cloud-platform/infrastructure/account/dockerhub_credentials"
  type        = "SecureString"
  value       = "PLACEHOLDER"
  description = "infrastructure/account terraform secret: dockerhub_credentials"

  overwrite = true

  lifecycle {
    ignore_changes = [value]
  }
}

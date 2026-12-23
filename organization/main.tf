# The AWS organization: one account per job, so a mistake in one cannot reach
# the others. Applied from the management account by the cloud team; every
# other layer (network, platform, platform-infra) runs inside these accounts.
terraform {
  required_version = ">= 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.70"
    }
  }
  backend "s3" {
    bucket = "larkspan-terraform-state"
    key    = "landing-zone/organization.tfstate"
    region = "us-west-2"
  }
}

provider "aws" {
  region = "us-west-2"
}

resource "aws_organizations_organization" "larkspan" {
  feature_set                   = "ALL"
  aws_service_access_principals = ["sso.amazonaws.com", "config.amazonaws.com", "cloudtrail.amazonaws.com"]
  enabled_policy_types          = ["SERVICE_CONTROL_POLICY"]
}

resource "aws_organizations_organizational_unit" "infrastructure" {
  name      = "Infrastructure"
  parent_id = aws_organizations_organization.larkspan.roots[0].id
}

resource "aws_organizations_organizational_unit" "workloads" {
  name      = "Workloads"
  parent_id = aws_organizations_organization.larkspan.roots[0].id
}

resource "aws_organizations_organizational_unit" "security" {
  name      = "Security"
  parent_id = aws_organizations_organization.larkspan.roots[0].id
}

# Shared networking: the VPC, the transit gateway and the VPN to the data centre.
resource "aws_organizations_account" "network" {
  name      = "larkspan-network"
  email     = "aws+network@larkspan.example"
  parent_id = aws_organizations_organizational_unit.infrastructure.id
}

# The EKS cluster, the nginx edge tier and the build agents.
resource "aws_organizations_account" "platform" {
  name      = "larkspan-platform"
  email     = "aws+platform@larkspan.example"
  parent_id = aws_organizations_organizational_unit.infrastructure.id
}

# The 2023 platform's data stores, registries, secrets and roles.
resource "aws_organizations_account" "production" {
  name      = "larkspan-production"
  email     = "aws+production@larkspan.example"
  parent_id = aws_organizations_organizational_unit.workloads.id
}

# Audit logs, kept where nobody who runs workloads can delete them.
resource "aws_organizations_account" "security" {
  name      = "larkspan-security"
  email     = "aws+security@larkspan.example"
  parent_id = aws_organizations_organizational_unit.security.id
}

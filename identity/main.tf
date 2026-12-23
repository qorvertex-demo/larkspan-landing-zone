# Who may sign in to which account, through IAM Identity Center. The groups
# themselves live in the company directory; this only grants them access.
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
    key    = "landing-zone/identity.tfstate"
    region = "us-west-2"
  }
}

provider "aws" {
  region = "us-west-2"
}

data "terraform_remote_state" "organization" {
  backend = "s3"
  config = {
    bucket = "larkspan-terraform-state"
    key    = "landing-zone/organization.tfstate"
    region = "us-west-2"
  }
}

data "aws_ssoadmin_instances" "this" {}

locals {
  instance_arn      = tolist(data.aws_ssoadmin_instances.this.arns)[0]
  identity_store_id = tolist(data.aws_ssoadmin_instances.this.identity_store_ids)[0]

  # Group → the accounts it administers.
  grants = {
    "network-engineers" = data.terraform_remote_state.organization.outputs.network_account_id
    "platform-team"     = data.terraform_remote_state.organization.outputs.platform_account_id
    "commerce-oncall"   = data.terraform_remote_state.organization.outputs.production_account_id
  }
}

resource "aws_ssoadmin_permission_set" "admin" {
  name             = "LarkspanAdministrator"
  instance_arn     = local.instance_arn
  session_duration = "PT4H"
}

resource "aws_ssoadmin_managed_policy_attachment" "admin" {
  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.admin.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

data "aws_identitystore_group" "group" {
  for_each          = local.grants
  identity_store_id = local.identity_store_id
  alternate_identifier {
    unique_attribute {
      attribute_path  = "DisplayName"
      attribute_value = each.key
    }
  }
}

resource "aws_ssoadmin_account_assignment" "grant" {
  for_each           = local.grants
  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.admin.arn
  principal_type     = "GROUP"
  principal_id       = data.aws_identitystore_group.group[each.key].group_id
  target_type        = "AWS_ACCOUNT"
  target_id          = each.value
}

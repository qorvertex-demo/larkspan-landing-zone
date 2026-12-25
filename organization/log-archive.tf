# The organization's CloudTrail archive: every account's trail writes here.
# Pinned to v1.0.0, the release that still takes a canned ACL; v2.0.0 drops it.
module "log_archive" {
  source      = "git::https://github.com/qorvertex-demo/larkspan-terraform-modules.git//modules/s3-bucket?ref=v1.0.0"
  name        = "larkspan-org-cloudtrail"
  acl         = "log-delivery-write"
  environment = "management"
  team        = "cloud"
}

resource "aws_cloudtrail" "organization" {
  name                  = "larkspan-organization"
  s3_bucket_name        = module.log_archive.bucket_id
  is_organization_trail = true
  is_multi_region_trail = true
  depends_on            = [aws_organizations_organization.larkspan]
}

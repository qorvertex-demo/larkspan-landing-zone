# What no account below the root may do, whoever is signed in.
resource "aws_organizations_policy" "us_regions_only" {
  name        = "larkspan-us-regions-only"
  description = "Workloads run in us-west-2 and us-east-1 only."
  content = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "DenyOtherRegions"
      Effect    = "Deny"
      NotAction = ["iam:*", "organizations:*", "sts:*", "support:*", "route53:*", "cloudfront:*"]
      Resource  = "*"
      Condition = { StringNotEquals = { "aws:RequestedRegion" = ["us-west-2", "us-east-1"] } }
    }]
  })
}

resource "aws_organizations_policy" "keep_audit_trail" {
  name        = "larkspan-keep-audit-trail"
  description = "Nobody stops or deletes the organization's CloudTrail."
  content = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Deny"
      Action   = ["cloudtrail:StopLogging", "cloudtrail:DeleteTrail"]
      Resource = "*"
    }]
  })
}

resource "aws_organizations_policy_attachment" "regions_infrastructure" {
  policy_id = aws_organizations_policy.us_regions_only.id
  target_id = aws_organizations_organizational_unit.infrastructure.id
}

resource "aws_organizations_policy_attachment" "regions_workloads" {
  policy_id = aws_organizations_policy.us_regions_only.id
  target_id = aws_organizations_organizational_unit.workloads.id
}

resource "aws_organizations_policy_attachment" "audit_root" {
  policy_id = aws_organizations_policy.keep_audit_trail.id
  target_id = aws_organizations_organization.larkspan.roots[0].id
}

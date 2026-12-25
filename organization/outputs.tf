# Read by every layer above through terraform_remote_state "landing_zone".
output "network_account_id" {
  description = "The account the network layer is applied in."
  value       = aws_organizations_account.network.id
}

output "platform_account_id" {
  description = "The account the platform layer is applied in."
  value       = aws_organizations_account.platform.id
}

output "production_account_id" {
  description = "The account platform-infra is applied in."
  value       = aws_organizations_account.production.id
}

output "security_account_id" {
  value = aws_organizations_account.security.id
}

output "workloads_ou_id" {
  value = aws_organizations_organizational_unit.workloads.id
}

output "log_archive_bucket_arn" {
  value = module.log_archive.bucket_arn
}

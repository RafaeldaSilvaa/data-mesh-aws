output "sor_bucket_names" {
  description = "Names of SOR buckets"
  value       = module.producer_account.sor_bucket_names
}

output "central_access_role_arn" {
  description = "ARN of the central access role"
  value       = module.producer_account.central_access_role_arn
}

output "assume_central_role_arn" {
  description = "ARN of the assume central role"
  value       = module.producer_account.assume_central_role_arn
}
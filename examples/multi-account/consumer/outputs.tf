output "central_access_role_arn" {
  description = "ARN of the central access role"
  value       = module.consumer_account.central_access_role_arn
}

output "assume_central_role_arn" {
  description = "ARN of the assume central role"
  value       = module.consumer_account.assume_central_role_arn
}

output "athena_workgroup_name" {
  description = "Name of the Athena workgroup"
  value       = module.consumer_account.athena_workgroup_name
}
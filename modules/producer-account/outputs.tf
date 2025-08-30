output "sor_bucket_names" {
  description = "Names of SOR buckets"
  value       = { for k, v in module.sor_buckets : k => v.bucket_name }
}

# output "central_access_role_arn" {
#   description = "ARN of the central access role"
#   value       = module.central_access_role.role_arn
# }

# output "assume_central_role_arn" {
#   description = "ARN of the assume central role"
#   value       = module.assume_central_role.role_arn
# }
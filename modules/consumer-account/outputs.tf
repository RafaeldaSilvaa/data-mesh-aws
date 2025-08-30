output "central_access_role_arn" {
  description = "ARN of the central access role"
  value       = module.central_access_role.role_arn
}

output "assume_central_role_arn" {
  description = "ARN of the assume central role"
  value       = module.assume_central_role.role_arn
}

output "athena_workgroup_name" {
  description = "Name of the Athena workgroup"
  value       = aws_athena_workgroup.data_mesh.name
}
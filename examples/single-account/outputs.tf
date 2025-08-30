output "kms_key_arn" {
  description = "ARN of the KMS key"
  value       = module.data_mesh.kms_key_arn
}

output "sot_bucket_names" {
  description = "Names of SOT buckets"
  value       = module.data_mesh.sot_bucket_names
}

output "spec_bucket_names" {
  description = "Names of SPEC buckets"
  value       = module.data_mesh.spec_bucket_names
}

output "glue_database_names" {
  description = "Names of Glue databases"
  value       = module.data_mesh.glue_database_names
}

output "sor_bucket_names" {
  description = "Names of SOR buckets"
  value       = module.producer.sor_bucket_names
}

output "athena_workgroup_name" {
  description = "Name of the Athena workgroup"
  value       = module.consumer.athena_workgroup_name
}
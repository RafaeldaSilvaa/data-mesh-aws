output "kms_key_arn" {
  description = "ARN of the KMS key"
  value       = module.central_account.kms_key_arn
}

output "producer_role_arn" {
  description = "ARN of the producer role"
  value       = module.central_account.producer_role_arn
}

output "consumer_role_arn" {
  description = "ARN of the consumer role"
  value       = module.central_account.consumer_role_arn
}

output "sot_bucket_names" {
  description = "Names of SOT buckets"
  value       = module.central_account.sot_bucket_names
}

output "spec_bucket_names" {
  description = "Names of SPEC buckets"
  value       = module.central_account.spec_bucket_names
}

output "glue_database_names" {
  description = "Names of Glue databases"
  value       = module.central_account.glue_database_names
}

output "firehose_names" {
  description = "Names of Firehose delivery streams"
  value       = module.central_account.firehose_names
}
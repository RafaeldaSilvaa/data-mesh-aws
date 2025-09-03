output "kms_key_arn" {
  description = "ARN of the KMS key"
  value       = module.kms_key.key_arn
}

output "producer_role_arn" {
  description = "ARN of the producer role"
  value       = module.producer_role.role_arn
}

output "consumer_role_arn" {
  description = "ARN of the consumer role"
  value       = module.consumer_role.role_arn
}

output "sot_bucket_names" {
  description = "Names of SOT buckets"
  value       = { for k, v in module.sot_buckets : k => v.bucket_name }
}

output "spec_bucket_names" {
  description = "Names of SPEC buckets"
  value       = { for k, v in module.spec_buckets : k => v.bucket_name }
}

output "glue_database_names" {
  description = "Names of Glue databases"
  value       = { for k, v in module.glue_databases : k => v.database_name }
}

# output "firehose_names" {
#   description = "Names of Firehose delivery streams"
#   value       = { for k, v in module.firehose : k => v.firehose_name }
# }

output "ingestion_api_invoke_url" {
  description = "URL de invocação para a API de Ingestão."
  value       = module.secure_ingestion_api.invoke_url
}

output "user_management_api_invoke_url" {
  description = "URL de invocação para a API de Gerenciamento de Usuários."
  value       = module.user_management_api.invoke_url
}

output "cognito_user_pool_id" {
  description = "ID do Cognito User Pool compartilhado."
  value       = module.cognito.user_pool_id
}
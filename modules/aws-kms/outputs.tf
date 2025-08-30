output "key_arn" {
  description = "ARN da chave KMS"
  value       = aws_kms_key.this.arn
}

output "key_id" {
  description = "ID da chave KMS"
  value       = aws_kms_key.this.key_id
}

output "alias_arn" {
  description = "ARN do alias da chave KMS"
  value       = aws_kms_alias.this.arn
}
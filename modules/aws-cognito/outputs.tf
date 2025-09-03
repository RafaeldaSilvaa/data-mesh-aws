output "user_pool_id" {
  description = "O ID do Cognito User Pool criado."
  value       = aws_cognito_user_pool.user_pool.id
}

output "user_pool_arn" {
  description = "O ARN do Cognito User Pool criado."
  value       = aws_cognito_user_pool.user_pool.arn
}

output "cognito_client_id" {
  value = aws_cognito_user_pool_client.client.id
}

output "cognito_client_secret" {
  value     = aws_cognito_user_pool_client.client.client_secret
  sensitive = true
}
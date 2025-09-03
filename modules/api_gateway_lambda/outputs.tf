output "invoke_url" {
  description = "URL base de invocação para o stage da API."
  value       = aws_api_gateway_stage.api_stage.invoke_url
}
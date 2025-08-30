output "data_lake_settings" {
  description = "Configurações do data lake"
  value       = aws_lakeformation_data_lake_settings.this
}

output "database_permissions" {
  description = "Permissões de banco de dados configuradas"
  value       = aws_lakeformation_permissions.database
}

output "table_permissions" {
  description = "Permissões de tabela configuradas"
  value       = aws_lakeformation_permissions.table
}

output "s3_resources" {
  description = "Recursos S3 registrados"
  value       = aws_lakeformation_resource.s3
}
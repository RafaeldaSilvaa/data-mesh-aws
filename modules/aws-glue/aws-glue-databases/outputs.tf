output "database_name" {
  description = "Nome do banco de dados Glue"
  value       = aws_glue_catalog_database.this.name
}

output "database_arn" {
  description = "ARN do banco de dados Glue"
  value       = aws_glue_catalog_database.this.arn
}
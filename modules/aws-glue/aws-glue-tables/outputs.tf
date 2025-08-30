output "table_names" {
  value = { for k, t in aws_glue_catalog_table.this : k => t.name }
}

output "table_arns" {
  value = { for k, t in aws_glue_catalog_table.this : k => t.arn }
}

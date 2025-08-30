resource "aws_glue_catalog_database" "this" {
  name        = var.database_name
  description = var.description_database
  catalog_id  = var.catalog_id
  location_uri = var.location_uri
  parameters   = var.parameters

  tags = var.tags
}
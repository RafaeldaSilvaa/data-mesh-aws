resource "aws_lakeformation_data_lake_settings" "this" {
  catalog_id = var.catalog_id
  admins     = var.admins
}

# Database permissions using count instead of for_each
resource "aws_lakeformation_permissions" "database" {
  count = length(var.database_permissions)

  principal   = var.database_permissions[count.index].principal
  permissions = var.database_permissions[count.index].permissions

  database {
    name       = var.database_permissions[count.index].database_name
    catalog_id = var.catalog_id
  }
}

# Table permissions using count instead of for_each
resource "aws_lakeformation_permissions" "table" {
  count = length(var.table_permissions)

  principal   = var.table_permissions[count.index].principal
  permissions = var.table_permissions[count.index].permissions

  table {
    database_name = var.table_permissions[count.index].database_name
    name          = var.table_permissions[count.index].table_name
    catalog_id    = var.catalog_id
  }
}

# S3 resources using count instead of for_each
resource "aws_lakeformation_resource" "s3" {
  count = length(var.s3_locations)

  arn      = var.s3_locations[count.index]
  role_arn = var.role_arn
}
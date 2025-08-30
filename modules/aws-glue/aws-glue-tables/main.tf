resource "aws_glue_catalog_table" "this" {
  for_each      = var.data_domains
  name          = "table_${each.value}_raw_${var.environment}"
  database_name = var.glue_databases[each.value].database_name
  description   = "Raw data table for ${each.value} domain"
  table_type    = "EXTERNAL_TABLE"

  parameters = {
    EXTERNAL              = "TRUE"
    "parquet.compression" = "SNAPPY"
  }

  storage_descriptor {
    location      = "s3://${var.sot_buckets[each.value].bucket_name}/"
    input_format  = "org.apache.hadoop.hive.ql.io.parquet.MapredParquetInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.parquet.MapredParquetOutputFormat"

    ser_de_info {
      name                  = "my-serde"
      serialization_library = "org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe"
      parameters = {
        "serialization.format" = "1"
      }
    }

    columns {
      name    = "id"
      type    = "string"
      comment = "Unique identifier"
    }
    columns {
      name    = "timestamp"
      type    = "timestamp"
      comment = "Event timestamp"
    }
    columns {
      name    = "data"
      type    = "string"
      comment = "JSON data payload"
    }
  }
}

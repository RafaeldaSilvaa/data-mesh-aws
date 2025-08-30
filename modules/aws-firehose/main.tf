resource "aws_kinesis_firehose_delivery_stream" "this" {
  name        = var.name
  destination = var.destination

  dynamic "kinesis_source_configuration" {
    for_each = var.kinesis_stream_arn != null ? [1] : []
    content {
      kinesis_stream_arn = var.kinesis_stream_arn
      role_arn           = var.role_arn
    }
  }

  extended_s3_configuration {
  role_arn           = var.role_arn
  bucket_arn         = var.bucket_arn
  buffering_size = var.enable_data_format_conversion ? max(var.buffering_size, 64) : var.buffering_size
  buffering_interval = var.buffering_interval
  compression_format = "UNCOMPRESSED" # obrigatório quando conversão está ativa

  data_format_conversion_configuration {
    input_format_configuration {
      deserializer {
        open_x_json_ser_de {}
      }
    }
    output_format_configuration {
      serializer {
        parquet_ser_de {
          compression = "SNAPPY"
        }
      }
    }
    schema_configuration {
      database_name = var.database_name
      table_name    = var.table_name
      role_arn      = var.role_arn
    }
  }
}


  tags = var.tags
}
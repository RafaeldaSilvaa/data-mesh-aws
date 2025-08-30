output "firehose_arn" {
  description = "ARN do Firehose delivery stream"
  value       = aws_kinesis_firehose_delivery_stream.this.arn
}

output "firehose_name" {
  description = "Nome do Firehose delivery stream"
  value       = aws_kinesis_firehose_delivery_stream.this.name
}
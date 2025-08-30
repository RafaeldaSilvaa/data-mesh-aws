variable "name" {
  description = "Nome do stream do Firehose"
  type        = string
}

variable "destination" {
  description = "Destino do Firehose (extended_s3, redshift, elasticsearch, splunk, http_endpoint)"
  type        = string
  default     = "extended_s3"
}

variable "kinesis_stream_arn" {
  description = "ARN do stream Kinesis de origem"
  type        = string
  default     = null
}

variable "role_arn" {
  description = "ARN da role do IAM para o Firehose"
  type        = string
}

variable "bucket_arn" {
  description = "ARN do bucket S3 de destino"
  type        = string
  default     = null
}

variable "buffering_size" {
  description = "Tamanho do buffer em MB"
  type        = number
  default     = 5
}

variable "buffering_interval" {
  description = "Intervalo de buffer em segundos"
  type        = number
  default     = 300
}

variable "compression_format" {
  description = "Formato de compressão (UNCOMPRESSED, GZIP, ZIP, Snappy, HADOOP_SNAPPY)"
  type        = string
  default     = "GZIP"
}

variable "enable_data_format_conversion" {
  description = "Habilitar conversão de formato de dados"
  type        = bool
  default     = true
}

variable "serde_format" {
  description = "Formato SerDe (open_x_json, hive_json)"
  type        = string
  default     = "open_x_json"
}

variable "database_name" {
  description = "Nome do banco de dados Glue para schema"
  type        = string
  default     = null
}

variable "table_name" {
  description = "Nome da tabela Glue para schema"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags para os recursos"
  type        = map(string)
  default     = {}
}
variable "bucket_name" {
  description = "Nome do bucket S3"
  type        = string
}

variable "versioning_enabled" {
  description = "Habilitar versionamento do bucket"
  type        = bool
  default     = true
}

variable "kms_key_arn" {
  description = "ARN da chave KMS para criptografia"
  type        = string
  default     = null
}

variable "bucket_policy" {
  description = "Política do bucket S3"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags para os recursos"
  type        = map(string)
  default     = {}
}
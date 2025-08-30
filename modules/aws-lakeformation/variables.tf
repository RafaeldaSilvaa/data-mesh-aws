variable "catalog_id" {
  description = "ID do catálogo de dados"
  type        = string
}

variable "admins" {
  description = "Lista de ARNs dos administradores do Lake Formation"
  type        = list(string)
}

variable "database_permissions" {
  description = "Lista de permissões de banco de dados"
  type = list(object({
    principal      = string
    permissions    = list(string)
    database_name  = string
  }))
  default = []
}

variable "table_permissions" {
  description = "Lista de permissões de tabela"
  type = list(object({
    principal      = string
    permissions    = list(string)
    database_name  = string
    table_name     = string
  }))
  default = []
}

variable "s3_locations" {
  description = "Lista de localizações S3 para registrar"
  type        = list(string)
  default     = []
}

variable "role_arn" {
  description = "ARN da role para acessar recursos S3"
  type        = string
  default     = null
}
variable "database_name" {
  description = "Nome do banco de dados Glue"
  type        = string
  default     = "test_database"
}

variable "description_database" {
  description = "Descrição do banco de dados Glue"
  type        = string
  default     = ""
}

variable "catalog_id" {
  description = "ID do catálogo Glue"
  type        = string
  default     = null
}

variable "location_uri" {
  description = "URI de localização do banco de dados"
  type        = string
  default     = null
}

variable "parameters" {
  description = "Parâmetros do banco de dados"
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags para os recursos"
  type        = map(string)
  default     = {}
}
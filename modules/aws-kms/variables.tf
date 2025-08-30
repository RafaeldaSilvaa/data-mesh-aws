variable "description" {
  description = "Descrição da chave KMS"
  type        = string
}

variable "deletion_window_in_days" {
  description = "Período de espera para exclusão (7-30)"
  type        = number
  default     = 30
}

variable "enable_key_rotation" {
  description = "Habilitar rotação automática de chaves"
  type        = bool
  default     = true
}

variable "policy" {
  description = "Política da chave KMS"
  type        = string
  default     = null
}

variable "alias" {
  description = "Alias da chave KMS"
  type        = string
}

variable "tags" {
  description = "Tags para os recursos"
  type        = map(string)
  default     = {}
}
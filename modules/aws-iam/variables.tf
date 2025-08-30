variable "name" {
  description = "Nome da role IAM"
  type        = string
}

variable "assume_role_policy" {
  description = "Política de assume role"
  type        = string
}

variable "description" {
  description = "Descrição da role IAM"
  type        = string
  default     = ""
}

variable "managed_policy_arns" {
  description = "ARNs das políticas gerenciadas a serem anexadas"
  type        = list(string)
  default     = []
}

variable "custom_policy" {
  description = "Política personalizada em JSON"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags para os recursos"
  type        = map(string)
  default     = {}
}
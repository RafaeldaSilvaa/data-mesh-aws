variable "central_account_id" {
  description = "ID da conta central da AWS."
  type        = string
}

variable "producer_account_ids" {
  description = "Lista de IDs das contas produtoras."
  type        = list(string)
  default     = []
}

variable "consumer_account_ids" {
  description = "Lista de IDs das contas consumidoras."
  type        = list(string)
  default     = []
}

variable "data_domains" {
  description = "Lista de domínios de dados."
  type        = list(string)
  default     = ["sales", "marketing", "finance", "operations"]
}

variable "environment" {
  description = "Ambiente da implantação (ex: 'dev', 'stg', 'prd')."
  type        = string
  default     = "dev"
}

variable "tags" {
  description = "Tags comuns para aplicar a todos os recursos."
  type        = map(string)
  default     = {}
}

variable "aws_region" {
  description = "Região da AWS para implantar os recursos."
  type        = string
  default     = "us-east-1"
}

variable "app_name" {
  description = "Nome base para os recursos do projeto, como 'data-mesh'."
  type        = string
}
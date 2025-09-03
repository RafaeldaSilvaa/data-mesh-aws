variable "environment" {
  description = "O ambiente da implantação (ex: dev, stg, prd)."
  type        = string
}

variable "app_name" {
  description = "Nome base para os recursos, como 'data-mesh'."
  type        = string
}

variable "tags" {
  description = "Tags a serem aplicadas aos recursos."
  type        = map(string)
  default     = {}
}

variable "callback_urls" {
  description = "Lista de URLs de callback para o client do Cognito."
  type        = list(string)
}

# variable "logout_urls" {
#   description = "Lista de URLs de logout para o client do Cognito."
#   type        = list(string)
# }
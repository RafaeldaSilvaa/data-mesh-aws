variable "api_name" {
  description = "Nome único para a API (ex: 'ingestion-api')."
  type        = string
}

variable "api_description" {
  description = "Descrição para o API Gateway."
  type        = string
}

variable "environment" {
  description = "Ambiente (dev, stg, prd)."
  type        = string
}

variable "tags" {
  description = "Tags para os recursos."
  type        = map(string)
}

variable "user_pool_arn" {
  description = "ARN do Cognito User Pool para usar como autorizador."
  type        = string
}

variable "lambda_function_name" {
  description = "Nome da função Lambda."
  type        = string
}

variable "lambda_source_path" {
  description = "Caminho para o diretório com o código da Lambda."
  type        = string
}

variable "lambda_handler" {
  description = "Handler da função Lambda (ex: 'index.handler')."
  type        = string
  default     = "index.handler"
}

variable "lambda_runtime" {
  description = "Runtime da função Lambda (ex: 'python3.9')."
  type        = string
  default     = "python3.9"
}

variable "lambda_iam_policy_document" {
  description = "Documento de política IAM em formato JSON para a role da Lambda."
  type        = string
}

variable "lambda_environment_variables" {
  description = "Variáveis de ambiente para a função Lambda."
  type        = map(string)
  default     = {}
}

variable "api_path_parts" {
  description = "Lista de partes do caminho da API (ex: ['{domain}', '{table}']). A raiz é criada automaticamente."
  type        = list(string)
}

variable "http_methods" {
  description = "Lista de métodos HTTP a serem criados no último recurso do caminho (ex: ['POST', 'DELETE'])."
  type        = list(string)
  default     = ["POST"]
}
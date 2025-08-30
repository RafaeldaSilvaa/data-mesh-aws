variable "central_account_id" {
  description = "Central account ID"
  type        = string
}

variable "central_producer_role_arn" {
  description = "ARN of producer role in central account"
  type        = string
}

variable "kms_key_arn" {
  description = "ARN of KMS key in central account"
  type        = string
}

variable "data_domains" {
  description = "List of data domains"
  type        = list(string)
  default     = ["sales", "marketing", "finance"]
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "prod"
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default = {
    Project     = "DataMesh"
    Environment = "prod"
    ManagedBy   = "Terraform"
  }
}
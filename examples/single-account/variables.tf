variable "region" {
  description = "AWS region"
  type        = string
}

variable "account_id" {
  description = "AWS account ID"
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
  default     = "dev"
}

variable "app_name" {
  description = "Application name"
  type        = string
  default     = "data-mesh"
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default = {
    Project     = "DataMesh"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}
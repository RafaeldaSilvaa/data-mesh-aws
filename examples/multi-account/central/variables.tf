variable "central_account_id" {
  description = "Central account ID"
  type        = string
}

variable "producer_account_ids" {
  description = "List of producer account IDs"
  type        = list(string)
  default     = []
}

variable "consumer_account_ids" {
  description = "List of consumer account IDs"
  type        = list(string)
  default     = []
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
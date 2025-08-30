variable "data_domains" {
  type = set(string)
}

variable "environment" {
  type = string
}

variable "sot_buckets" {
  type = map(any)
}

variable "glue_databases" {
  type = map(any)
}

variable "tags" {
  type = map(string)
}
module "producer_account" {
  source = "../../../modules/producer-account"

  central_account_id      = var.central_account_id
  central_producer_role_arn = var.central_producer_role_arn
  kms_key_arn            = var.kms_key_arn
  data_domains           = var.data_domains
  environment            = var.environment
  tags                   = var.tags
}
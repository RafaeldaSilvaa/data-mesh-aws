module "consumer_account" {
  source = "../../../modules/consumer-account"

  central_account_id      = var.central_account_id
  central_consumer_role_arn = var.central_consumer_role_arn
  data_domains           = var.data_domains
  environment            = var.environment
  tags                   = var.tags
}
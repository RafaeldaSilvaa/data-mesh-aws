module "central_account" {
  source = "../../../modules/central-account"

  central_account_id  = var.central_account_id
  producer_account_ids = var.producer_account_ids
  consumer_account_ids = var.consumer_account_ids
  data_domains        = var.data_domains
  environment         = var.environment
  tags                = var.tags
}
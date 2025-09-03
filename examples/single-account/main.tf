module "data_mesh" {
  source = "../../modules/central-account"

  central_account_id   = var.account_id
  producer_account_ids = [var.account_id]
  consumer_account_ids = [var.account_id]
  data_domains         = var.data_domains
  app_name             = var.app_name
  environment          = var.environment
  tags                 = var.tags
}

module "producer" {
  source = "../../modules/producer-account"

  central_account_id        = var.account_id
  central_producer_role_arn = module.data_mesh.producer_role_arn
  kms_key_arn               = module.data_mesh.kms_key_arn
  data_domains              = var.data_domains
  environment               = var.environment
  tags                      = var.tags
  
  depends_on = [ module.data_mesh]
}

module "consumer" {
  source = "../../modules/consumer-account"

  central_account_id        = var.account_id
  central_consumer_role_arn = module.data_mesh.consumer_role_arn
  kms_key_arn               = module.data_mesh.kms_key_arn
  data_domains              = var.data_domains
  environment               = var.environment
  tags                      = var.tags

  depends_on = [ module.data_mesh]
}
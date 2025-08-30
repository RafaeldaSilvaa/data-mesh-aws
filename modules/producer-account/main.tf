# S3 Buckets for SOR
module "sor_buckets" {
  source = "../aws-s3"

  for_each = toset(var.data_domains)

  bucket_name        = "data-mesh-sor-${each.value}-${data.aws_caller_identity.current.account_id}-${var.environment}"
  versioning_enabled = true
  kms_key_arn        = var.kms_key_arn
  tags               = merge(var.tags, { Domain = each.value, Layer = "SOR" })
}

# # IAM Role for central account access
# module "central_access_role" {
#   source = "../aws-iam"

#   name               = "DataMeshCentralAccessRole-${var.environment}"
#   assume_role_policy = templatefile("${path.module}/templates/central-assume-role-policy.json.tpl", {
#     central_account_id = var.central_account_id
#   })
#   description = "IAM role for central account access"
#   custom_policy = templatefile(
#   "${path.module}/templates/producer-central-access-policy.json.tpl",
#   {
#     all_bucket_arns = concat(
#       [for bucket in module.sor_buckets : bucket.bucket_arn],
#       [for bucket in module.sor_buckets : "${bucket.bucket_arn}/*"]
#     )
#   }
# )

#   tags = var.tags
# }

# IAM Policy for producers to assume central role
# module "assume_central_role" {
#   source = "../aws-iam"

#   name               = "DataMeshAssumeCentralRole-${var.environment}"
#   assume_role_policy = templatefile(
#   "${path.module}/templates/assume-central-role-policy.json.tpl",
#   {
#     central_account_id = var.central_account_id
#   }
# )

#   description = "IAM role to assume central producer role"
#   custom_policy = templatefile("${path.module}/templates/assume-central-role-policy-doc.json.tpl", {
#     central_producer_role_arn = var.central_producer_role_arn
#   })
#   tags = var.tags
# }

# Data current identity
data "aws_caller_identity" "current" {}
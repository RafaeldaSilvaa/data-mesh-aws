data "aws_caller_identity" "current" {}

# KMS Key for encryption - deve ser criado primeiro
module "kms_key" {
  source = "../aws-kms"

  description             = "KMS key for Data Mesh encryption in ${var.environment}"
  deletion_window_in_days = 7
  enable_key_rotation     = true
  alias                   = "data-mesh-${var.environment}"
  policy = templatefile(
    "${path.module}/templates/kms-policy.json.tpl",
    {
      central_account_id = var.central_account_id
      access_arns = concat(
        [for account in var.producer_account_ids : "arn:aws:iam::${account}:root"],
        [for account in var.consumer_account_ids : "arn:aws:iam::${account}:root"]
      )
    }
  )

  tags = var.tags
}

# module "sor_buckets" {
#   source = "../aws-s3"

#   for_each = toset(var.data_domains)

#   bucket_name        = "data-mesh-sor-${each.value}-${var.central_account_id}-${var.environment}"
#   versioning_enabled = true
#   kms_key_arn        = module.kms_key.key_arn
#   tags               = merge(var.tags, { Domain = each.value, Layer = "SOT" })

#   # Dependência explícita do KMS
#   depends_on = [module.kms_key]
# }

# S3 Buckets for SOT - dependem do KMS
module "sot_buckets" {
  source = "../aws-s3"

  for_each = toset(var.data_domains)

  bucket_name        = "data-mesh-sot-${each.value}-${var.central_account_id}-${var.environment}"
  versioning_enabled = true
  kms_key_arn        = module.kms_key.key_arn
  tags               = merge(var.tags, { Domain = each.value, Layer = "SOT" })

  # Dependência explícita do KMS
  depends_on = [module.kms_key]
}

# S3 Buckets for SPEC - dependem do KMS
module "spec_buckets" {
  source = "../aws-s3"

  for_each = toset(var.data_domains)

  bucket_name        = "data-mesh-spec-${each.value}-${var.central_account_id}-${var.environment}"
  versioning_enabled = true
  kms_key_arn        = module.kms_key.key_arn
  tags               = merge(var.tags, { Domain = each.value, Layer = "SPEC" })

  # Dependência explícita do KMS
  depends_on = [module.kms_key]
}

# Glue Databases - dependem dos buckets S3
module "glue_databases" {
  source = "../aws-glue/aws-glue-databases"

  for_each = toset(var.data_domains)

  database_name        = "data_mesh_${each.value}_${var.environment}"
  description_database = "Data Mesh database for ${each.value} domain"
  catalog_id           = var.central_account_id
  location_uri         = "s3://${module.sot_buckets[each.value].bucket_name}/"
  tags                 = merge(var.tags, { Domain = each.value })

  # Dependência explícita dos buckets S3
  depends_on = [module.sot_buckets, module.spec_buckets]
}

# Glue Tables for raw data
module "glue_tables" {
  source = "../aws-glue/aws-glue-tables"

  data_domains   = var.data_domains
  environment    = var.environment
  sot_buckets    = module.sot_buckets
  glue_databases = module.glue_databases
  tags           = var.tags

}

# IAM Roles for producers - dependem do KMS e buckets
module "producer_role" {
  source = "../aws-iam"

  name = "DataMeshProducerRole-${var.environment}"
  assume_role_policy = templatefile("${path.module}/templates/producer-assume-role-policy.json.tpl", {
    producer_arns = [for account in var.producer_account_ids : "arn:aws:iam::${account}:root"]
  })
  description = "IAM role for Data Mesh producers"
  managed_policy_arns = [
    "arn:aws:iam::aws:policy/AWSGlueConsoleFullAccess",
    "arn:aws:iam::aws:policy/AmazonS3FullAccess"
  ]
  custom_policy = templatefile(
    "${path.module}/templates/producer-policy.json.tpl",
    {
      all_bucket_arns = concat(
        [for bucket in module.sot_buckets : bucket.bucket_arn],
        [for bucket in module.sot_buckets : "${bucket.bucket_arn}/*"],
        [for bucket in module.spec_buckets : bucket.bucket_arn],
        [for bucket in module.spec_buckets : "${bucket.bucket_arn}/*"]
      )
      kms_key_arn = module.kms_key.key_arn
    }
  )

  tags = var.tags

  # Dependência explícita do KMS e buckets
  depends_on = [module.kms_key, module.sot_buckets, module.spec_buckets]
}

# IAM Roles for consumers - dependem do KMS e buckets
module "consumer_role" {
  source = "../aws-iam"

  name = "DataMeshConsumerRole-${var.environment}"
  assume_role_policy = templatefile(
    "${path.module}/templates/consumer-assume-role-policy.json.tpl",
    {
      consumer_arns = [
        for account in var.consumer_account_ids :
        "arn:aws:iam::${account}:root"
      ]
    }
  )

  description = "IAM role for Data Mesh consumers"
  managed_policy_arns = [
    "arn:aws:iam::aws:policy/AWSGlueConsoleFullAccess",
    "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess",
    "arn:aws:iam::aws:policy/AmazonAthenaFullAccess"
  ]
  custom_policy = templatefile(
    "${path.module}/templates/consumer-policy.json.tpl",
    {
      all_bucket_arns = concat(
        [for bucket in module.sot_buckets : bucket.bucket_arn],
        [for bucket in module.sot_buckets : "${bucket.bucket_arn}/*"],
        [for bucket in module.spec_buckets : bucket.bucket_arn],
        [for bucket in module.spec_buckets : "${bucket.bucket_arn}/*"]
      )
      kms_key_arn = module.kms_key.key_arn
    }
  )
  tags = var.tags

  # Dependência explícita do KMS e buckets
  depends_on = [module.kms_key, module.sot_buckets, module.spec_buckets]
}

# Lake Formation setup - depende de tudo acima
# Lake Formation setup
module "lakeformation" {
  source = "../aws-lakeformation"

  catalog_id   = var.central_account_id
  admins       = [data.aws_caller_identity.current.arn]
  s3_locations = [for domain in var.data_domains : "arn:aws:s3:::data-mesh-sot-${domain}-${var.central_account_id}-${var.environment}"]
  role_arn     = module.producer_role.role_arn
  database_permissions = [
    for domain in var.data_domains : {
      principal     = module.producer_role.role_arn
      permissions   = ["CREATE_TABLE", "ALTER", "DROP", "DESCRIBE"]
      database_name = "data_mesh_${domain}_${var.environment}"
    }
  ]
  table_permissions = [
    for domain in var.data_domains : {
      principal     = module.consumer_role.role_arn
      permissions   = ["SELECT", "DESCRIBE"]
      database_name = "data_mesh_${domain}_${var.environment}"
      table_name    = "table_${domain}_raw_${var.environment}"
    }
  ]

  depends_on = [
    module.kms_key,
    module.sot_buckets,
    module.spec_buckets,
    module.glue_databases,
    module.glue_tables, # Dependência adicionada
    module.producer_role,
    module.consumer_role
  ]
}

# Firehose for data ingestion - depende de tudo acima
# module "firehose" {
#   source = "../aws-firehose"

#   for_each = toset(var.data_domains)

#   name        = "data-mesh-ingestion-${each.value}-${var.environment}"
#   destination = "extended_s3"
#   role_arn    = module.producer_role.role_arn
#   bucket_arn  = module.sot_buckets[each.value].bucket_arn
#   database_name = module.glue_databases[each.value].database_name
#   table_name    = "raw_${each.value}"
#   tags        = merge(var.tags, { Domain = each.value })

#   # Dependência explícita de todos os recursos anteriores
#   depends_on = [
#     module.kms_key,
#     module.sot_buckets,
#     module.spec_buckets,
#     module.glue_databases,
#     module.producer_role,
#     module.consumer_role,
#     module.lakeformation
#   ]
# }

# --- Módulo de Autenticação (Cognito) ---
# Criado uma única vez e compartilhado entre as APIs.
module "cognito" {
  source = "../aws-cognito"

  environment   = var.environment
  app_name      = var.app_name
  tags          = var.tags
  callback_urls = ["https://oauth.pstmn.io/v1/callback"] # Exemplo
}

# --- API 1: Ingestão Segura ---
# Utiliza o módulo genérico `api_gateway_lambda` com suas configurações específicas.
module "secure_ingestion_api" {
  source = "../api_gateway_lambda"

  # Configurações gerais
  api_name        = "${var.app_name}-ingestion-api-${var.environment}"
  api_description = "API segura para ingestão de dados no Data Mesh"
  environment     = var.environment
  tags            = var.tags
  user_pool_arn   = module.cognito.user_pool_arn

  # Configurações da Lambda
  lambda_function_name = "${var.app_name}-ingestion-lambda-${var.environment}"
  lambda_source_path   = "../../modules/lambda_code/ingestion"
  lambda_environment_variables = {
    #SOR_BUCKET_NAME = "TESTE" #module.sot_buckets.bucket_name #REVER, ESTÁ CRIANDO SÓ 1; REVER ESTRATEGIA
    GLUE_DATABASE = "TESTE" #module.glue_databases.database_name #REVER, ESTÁ CRIANDO SÓ 1; REVER ESTRATEGIA
    CATALOG_ID    = var.central_account_id
    ENVIRONMENT   = var.environment
    USER_POOL_ID  = module.cognito.user_pool_id
    TARGET_BUCKET = "data-mesh-sot-${var.data_domains[0]}-${var.central_account_id}-${var.environment}" #REVER, ESTÁ CRIANDO SÓ 1; REVER ESTRATEGIA
  }

  # Política IAM específica para a Lambda de ingestão
  lambda_iam_policy_document = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow",
        Action   = ["s3:PutObject"],
        Resource = "*"
      },
      {
        Effect   = "Allow",
        Action   = ["glue:GetTable", "glue:UpdateTable"],
        Resource = "*" # Idealmente, restrinja isso
      },
      {
        Effect   = "Allow",
        Action   = ["cognito-idp:AdminGetUser", "cognito-idp:AdminListGroupsForUser"],
        Resource = module.cognito.user_pool_arn
      },
      {
        Effect   = "Allow",
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"],
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })

  # Configurações da API
  api_path_parts = ["{domain}", "{table}"]
  http_methods   = ["POST"]
}

# --- API 2: Gerenciamento de Usuários ---
# Reutiliza o mesmo módulo `api_gateway_lambda` com outras configurações.
module "user_management_api" {
  source = "../api_gateway_lambda"

  # Configurações gerais
  api_name        = "${var.app_name}-user-mgmt-api-${var.environment}"
  api_description = "API para gerenciamento de usuários no Data Mesh"
  environment     = var.environment
  tags            = var.tags
  user_pool_arn   = module.cognito.user_pool_arn

  # Configurações da Lambda
  lambda_function_name = "${var.app_name}-user-mgmt-lambda-${var.environment}"
  lambda_source_path   = "../../modules/lambda_code/user_management"
  lambda_environment_variables = {
    ENVIRONMENT  = var.environment
    USER_POOL_ID = module.cognito.user_pool_id
  }

  # Política IAM específica para a Lambda de gerenciamento
  lambda_iam_policy_document = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "cognito-idp:AdminAddUserToGroup",
          "cognito-idp:AdminRemoveUserFromGroup",
          "cognito-idp:AdminGetUser"
        ],
        Resource = module.cognito.user_pool_arn
      },
      {
        Effect   = "Allow",
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"],
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })

  # Configurações da API
  api_path_parts = ["{domain}", "{username}"]
  http_methods   = ["POST", "DELETE"]
}

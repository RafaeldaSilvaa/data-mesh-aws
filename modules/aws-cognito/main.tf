# -------------------------
# Cognito User Pool
# -------------------------
resource "aws_cognito_user_pool" "user_pool" {
  name = "${var.app_name}-user-pool-${var.environment}"

  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]

  password_policy {
    minimum_length    = 8
    require_lowercase = true
    require_numbers   = true
    require_symbols   = true
    require_uppercase = true
  }

  schema {
    name                = "domain"
    attribute_data_type = "String"
    mutable             = true
    required            = false
  }

  tags = var.tags
}

# -------------------------
# Cognito User Pool Client
# -------------------------
resource "aws_cognito_user_pool_client" "client" {
  name         = "${var.app_name}-client-${var.environment}"
  user_pool_id = aws_cognito_user_pool.user_pool.id

  generate_secret = true

  # Fluxos de autenticação permitidos
  explicit_auth_flows = [
    "ALLOW_USER_PASSWORD_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH"
  ]

  # Configuração OAuth 2.0
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = ["code"] # Authorization Code Flow
  allowed_oauth_scopes                 = ["email", "openid"]

  callback_urls = ["https://oauth.pstmn.io/v1/callback"]

  # Apenas Cognito como provedor de identidade
  supported_identity_providers = ["COGNITO"]
}

# -------------------------
# Cognito User Pool Domain
# -------------------------
resource "aws_cognito_user_pool_domain" "domain" {
  domain       = "${var.app_name}-${var.environment}"
  user_pool_id = aws_cognito_user_pool.user_pool.id
}

# -------------------------
# Cognito User Group
# -------------------------
resource "aws_cognito_user_group" "admins" {
  name         = "admins"
  user_pool_id = aws_cognito_user_pool.user_pool.id
  description  = "Admin users group"
  precedence   = 1
}

# -------------------------
# Cognito User
# -------------------------
resource "aws_cognito_user" "test_user" {
  username             = "rafaeldasilva.98@hotmail.com"
  user_pool_id         = aws_cognito_user_pool.user_pool.id
  temporary_password   = "TempPass123!"
  force_alias_creation = false
  attributes = {
    email = "rafaeldasilva.98@hotmail.com"
  }
}

# -------------------------
# Associa usuário ao grupo
# -------------------------
resource "aws_cognito_user_in_group" "test_user_group" {
  user_pool_id = aws_cognito_user_pool.user_pool.id
  username     = aws_cognito_user.test_user.username
  group_name   = aws_cognito_user_group.admins.name
}

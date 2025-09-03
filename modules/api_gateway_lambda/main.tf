# --- IAM (Role e Policy para a Lambda) ---
resource "aws_iam_role" "lambda_role" {
  name = "${var.lambda_function_name}-role"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
  tags = var.tags
}

resource "aws_iam_policy" "lambda_policy" {
  name   = "${var.lambda_function_name}-policy"
  policy = var.lambda_iam_policy_document
}

resource "aws_iam_role_policy_attachment" "lambda_policy_attachment" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

# --- Lambda Function ---
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = var.lambda_source_path
  output_path = "${path.module}/${var.lambda_function_name}.zip"
}

resource "aws_lambda_function" "api_lambda" {
  filename         = data.archive_file.lambda_zip.output_path
  function_name    = var.lambda_function_name
  role             = aws_iam_role.lambda_role.arn
  handler          = var.lambda_handler
  runtime          = var.lambda_runtime
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  environment {
    variables = var.lambda_environment_variables
  }
  tags = var.tags
}

# --- API Gateway ---
resource "aws_api_gateway_rest_api" "api" {
  name        = var.api_name
  description = var.api_description
  tags        = var.tags
}

resource "aws_api_gateway_authorizer" "cognito_authorizer" {
  name          = "${var.api_name}-cognito-authorizer"
  type          = "COGNITO_USER_POOLS"
  rest_api_id   = aws_api_gateway_rest_api.api.id
  provider_arns = [var.user_pool_arn]
}


# Primeiro nível: {domain}
resource "aws_api_gateway_resource" "domain" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  parent_id   = aws_api_gateway_rest_api.api.root_resource_id
  path_part   = var.api_path_parts[0]
}

# Segundo nível: {username}
resource "aws_api_gateway_resource" "username" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  parent_id   = aws_api_gateway_resource.domain.id
  path_part   = var.api_path_parts[1]
}

# Último recurso da cadeia
locals {
  last_resource_id = aws_api_gateway_resource.username.id
}


resource "aws_api_gateway_method" "method" {
  for_each = toset(var.http_methods)

  rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id   = local.last_resource_id
  http_method   = each.key
  authorization = "COGNITO_USER_POOLS"
  authorizer_id = aws_api_gateway_authorizer.cognito_authorizer.id
}

resource "aws_api_gateway_integration" "integration" {
  for_each = toset(var.http_methods)

  rest_api_id             = aws_api_gateway_rest_api.api.id
  resource_id             = local.last_resource_id
  http_method             = aws_api_gateway_method.method[each.key].http_method
  integration_http_method = "POST" # Lambda Proxy integration always uses POST
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.api_lambda.invoke_arn
}

# --- Deployment e Stage ---
resource "aws_api_gateway_deployment" "api_deployment" {
  rest_api_id = aws_api_gateway_rest_api.api.id

  triggers = {
    redeployment = sha1(jsonencode(
      flatten([
        [aws_api_gateway_resource.domain.id, aws_api_gateway_resource.username.id],
        [for meth in aws_api_gateway_method.method : meth.id],
        [for integ in aws_api_gateway_integration.integration : integ.id]
      ])
    ))
  }

  lifecycle {
    create_before_destroy = true
  }
}


resource "aws_api_gateway_stage" "api_stage" {
  deployment_id = aws_api_gateway_deployment.api_deployment.id
  rest_api_id   = aws_api_gateway_rest_api.api.id
  stage_name    = var.environment
} 

# --- Permissão para API Gateway invocar a Lambda ---
resource "aws_lambda_permission" "apigw_permission" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.api_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.api.execution_arn}/*/*"
}
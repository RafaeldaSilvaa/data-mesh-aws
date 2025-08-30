# IAM Role for central account access
module "central_access_role" {
  source = "../aws-iam"

  name               = "DataMeshCentralAccessRole-${var.environment}"
  assume_role_policy = templatefile("${path.module}/templates/central-assume-role-policy.json.tpl", {
    central_account_id = var.central_account_id
  })
  description = "IAM role for central account access"
  tags        = var.tags
}

# IAM Policy for consumers to assume central role
module "assume_central_role" {
  source = "../aws-iam"

  name               = "DataMeshAssumeCentralRole-${var.environment}"
  assume_role_policy = templatefile(
  "${path.module}/templates/assume-central-role-policy.json.tpl",
  {
    central_account_id = var.central_account_id
  }
)

  description = "IAM role to assume central consumer role"
  custom_policy = templatefile("${path.module}/templates/assume-central-role-policy-doc.json.tpl", {
    central_consumer_role_arn = var.central_consumer_role_arn
  })
  tags = var.tags
}

# Athena workgroup for querying
resource "aws_athena_workgroup" "data_mesh" {
  name = "data-mesh-workgroup-${var.environment}"
  force_destroy = true
  
  configuration {
    enforce_workgroup_configuration    = true
    publish_cloudwatch_metrics_enabled = true
    
    result_configuration {
      output_location = "s3://athena-query-results-${data.aws_caller_identity.current.account_id}-${var.environment}/"
      
      encryption_configuration {
        encryption_option = "SSE_S3"
      }
    }
  }
  
  tags = var.tags
}

# Data current identity
data "aws_caller_identity" "current" {}
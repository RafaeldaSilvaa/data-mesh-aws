#!/bin/bash
# Script para gerar arquivos tfvars baseados em templates

set -e

ACCOUNT_TYPE=$1
ACCOUNT_ID=$2
ENVIRONMENT=$3

if [ -z "$ACCOUNT_TYPE" ] || [ -z "$ACCOUNT_ID" ] || [ -z "$ENVIRONMENT" ]; then
  echo "Uso: $0 <account-type> <account-id> <environment>"
  echo "Exemplo: $0 producer 123456789012 prod"
  exit 1
fi

case $ACCOUNT_TYPE in
  central)
    cat > terraform.tfvars << EOF
central_account_id = "$ACCOUNT_ID"
producer_account_ids = []
consumer_account_ids = []
data_domains = ["sales", "marketing", "finance"]
environment = "$ENVIRONMENT"
region = "us-east-1"

tags = {
  Project     = "DataMesh"
  Environment = "$ENVIRONMENT"
  ManagedBy   = "Terraform"
}
EOF
    ;;

  producer)
    CENTRAL_ACCOUNT_ID=$(terraform -chdir=../central output -raw central_account_id)
    PRODUCER_ROLE_ARN=$(terraform -chdir=../central output -raw producer_role_arn)
    KMS_KEY_ARN=$(terraform -chdir=../central output -raw kms_key_arn)
    
    cat > terraform.tfvars << EOF
central_account_id = "$CENTRAL_ACCOUNT_ID"
central_producer_role_arn = "$PRODUCER_ROLE_ARN"
kms_key_arn = "$KMS_KEY_ARN"
data_domains = ["sales", "marketing", "finance"]
environment = "$ENVIRONMENT"
region = "us-east-1"

tags = {
  Project     = "DataMesh"
  Environment = "$ENVIRONMENT"
  ManagedBy   = "Terraform"
}
EOF
    ;;

  consumer)
    CENTRAL_ACCOUNT_ID=$(terraform -chdir=../central output -raw central_account_id)
    CONSUMER_ROLE_ARN=$(terraform -chdir=../central output -raw consumer_role_arn)
    
    cat > terraform.tfvars << EOF
central_account_id = "$CENTRAL_ACCOUNT_ID"
central_consumer_role_arn = "$CONSUMER_ROLE_ARN"
data_domains = ["sales", "marketing", "finance"]
environment = "$ENVIRONMENT"
region = "us-east-1"

tags = {
  Project     = "DataMesh"
  Environment = "$ENVIRONMENT"
  ManagedBy   = "Terraform"
}
EOF
    ;;

  *)
    echo "Tipo de conta inválido. Use: central, producer ou consumer"
    exit 1
    ;;
esac

echo "Arquivo terraform.tfvars gerado para conta $ACCOUNT_TYPE"